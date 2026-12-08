USE [ClaimPayBack]
GO

/****** Object:  StoredProcedure [dbo].[usp_Out2ApproveMonitorReport_Select]    Script Date: 12/8/2026 8:53:07 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO





-- =============================================
-- Author:		Krekpon Dokkamklang
-- Create date: 2026-10-26
-- Description:	<Description,,>
-- Update By: Krekpon Dokkamklang  ปรับการ query ให้แสดงรายละเอียดของรายงาน ตอบกลับวางบิลบริษัทประกันภัย ไม่แสดงข้อมูลซ้ำและตรงกับ Detail ของ BillingRequestGroup
-- Update Date: 2026-10-29
-- Update By: Krekpon Dokkamklang  ปรับการ Join ให้เช็ค BillingRequestItemCode
-- Update Date: 2026-12-07
-- =============================================
CREATE PROCEDURE [dbo].[usp_Out2ApproveMonitorReport_Select]
	-- Add the parameters for the stored procedure here
@DateType				INT 
,@StartDate				DATETIME
,@EndDate				DATETIME
--DECLARE	@DateType				INT = 1
--	,@StartDate				DATETIME = '2026-10-26'
--	,@EndDate				DATETIME = '2026-10-26'
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    DECLARE @TempDataTmpBillingRequestResult TABLE (
			TempCode VARCHAR(100),
			BillingRequestGroup NVARCHAR(100),
            BillingRequestItemCode NVARCHAR(100),
			ItemCount INT,
			CoverAmount DECIMAL(16,2),
			PaymentAmount DECIMAL(16,2),
			BillingReceiveStatusId INT,
			ClaimType	NVARCHAR(20),
			BankName	NVARCHAR(100),
			BankAccountName NVARCHAR(100),
			BankAccountNumber NVARCHAR(100),
			BillingDate DATE,
			PaymentDate DATE,
			Remark3	NVARCHAR(255),
			CreatedDate DATE
)

INSERT INTO @TempDataTmpBillingRequestResult (
			TempCode,
			BillingRequestGroup,
            BillingRequestItemCode,
			ItemCount,
			CoverAmount,
			PaymentAmount,
			BillingReceiveStatusId,
			ClaimType,
			BankName,
			BankAccountName,
			BankAccountNumber,
			BillingDate,
			PaymentDate,
			Remark3,
			CreatedDate
			) 
SELECT	tbh.TmpCode,
		tbh.BillingRequestGroupCode,
        tbr.BillingRequestItemCode,
		COUNT(tbr.BillingRequestItemCode),
		(tbr.CoverAmount),
		(tbr.AmountPayment),
		tbh.BillingReceiveStatusId,
		tbh.ClaimTypeCode,
		tbr.BankName,
		tbr.BankAccountName,
		tbr.BankAccountNumber,
		tbh.BillingDate,
		tbr.PaymentDate,
		tbr.Remark3,
		tbh.CreatedDate

FROM TmpBillingReceiveResultHeader AS tbh
	 INNER JOIN TmpBillingRequestResult AS tbr
	 	ON tbh.TmpCode = tbr.TmpCode
WHERE  
		(	
			 @DateType = 1 AND ( tbr.PaymentDate >= @startDate AND tbr.PaymentDate <= @endDate ) 
			 OR
			 @DateType = 2 AND ( tbh.CreatedDate >= @startDate AND tbh.CreatedDate <= @endDate)
		)

        AND tbh.BillingReceiveStatusId = 2
        AND tbh.IsActive = 1
	
GROUP BY tbh.TmpCode,tbh.BillingRequestGroupCode,tbh.BillingReceiveStatusId,tbh.ClaimTypeCode,tbh.BillingDate,tbh.CreatedDate,tbr.AmountPayment,tbr.CoverAmount,tbr.PaymentDate,tbr.BankName,tbr.BankAccountName,
		 tbr.BankAccountNumber,tbr.Remark3,tbr.BillingRequestItemCode

;WITH DeduplicatedData AS
(
    SELECT
        tbrh.TempCode AS tempCode,
        tbrh.BillingDate AS BillingDate,
        be.Branch AS Branch,
        brg.InsuranceCompanyName AS insuranceName,
        be.ClaimHeaderGroupCode AS ClaimHeaderGroupCode,
        be.ClaimCode AS Code,
        chgt.ClaimHeaderGroupTypeName AS ClaimHearderGroupType,
        be.ClaimAdmitType AS ClaimAdmitType,
        mtc.Detail AS ClaimType,
        tbrh.BillingRequestGroup AS billingRequestGroup,
        tbrh.BillingRequestItemCode AS BillingRequestItemCode,
        tbrh.CreatedDate AS ReceiveDate,
        tbrh.CoverAmount AS PayTotal,
        tbrh.PaymentDate AS PaymentDate,
        tbrh.PaymentAmount AS AmountPayment,
        tbrh.BankName AS BankName,
        tbrh.BankAccountName AS BankAccountName,
        tbrh.BankAccountNumber AS BankAccountNumber,
        brs.BillingReceiveStatusName AS StatusName,
        tbrh.BillingReceiveStatusId AS StatusId,
        tbrh.Remark3 AS Remark3,
        ROW_NUMBER() OVER (
    PARTITION BY  -- 2026-12-07 ปรับการ Join ให้เช็ค BillingRequestItemCode
                tbrh.TempCode,
                tbrh.BillingRequestGroup,
                tbrh.BillingRequestItemCode,
                be.ClaimHeaderGroupCode,
                be.ClaimCode
    ORDER BY brrch.BillingRequestResultConfirmHeaderId DESC
) AS rn

    FROM @TempDataTmpBillingRequestResult AS tbrh
    LEFT JOIN BillingRequestGroup AS brg
        ON brg.BillingRequestGroupCode = tbrh.BillingRequestGroup
    LEFT JOIN BillingReceiveStatus AS brs
        ON brs.BillingReceiveStatusId = tbrh.BillingReceiveStatusId
    LEFT JOIN [SSS].[dbo].[MT_ClaimType] AS mtc
        ON mtc.Code = tbrh.ClaimType
    INNER JOIN BillingExport AS be
        ON be.BillingRequestGroupCode = tbrh.BillingRequestGroup
        AND be.BillingRequestItemCode = tbrh.BillingRequestItemCode --2026-12-07 ปรับการ Join ให้เช็ค BillingRequestItemCode
    LEFT JOIN BillingRequestResultConfirmDetail AS brrcd
        ON brrcd.BillingRequestItemCode = be.BillingRequestItemCode
    LEFT JOIN BillingRequestResultConfirmHeader AS brrch
        ON brrch.BillingRequestResultConfirmHeaderId =
           brrcd.BillingRequestResultConfirmHeaderId
    LEFT JOIN ClaimHeaderGroupType AS chgt
        ON chgt.ClaimHeaderGroupTypeId = brg.ClaimHeaderGroupTypeId
    WHERE brg.IsActive = 1
      AND brs.IsActive = 1
      AND tbrh.BillingReceiveStatusId = 2
)
SELECT
    tempCode,
    BillingDate,
    Branch,
    insuranceName,
    ClaimHeaderGroupCode,
    Code,
    ClaimHearderGroupType,
    ClaimAdmitType,
    ClaimType,
    billingRequestGroup,
    BillingRequestItemCode,
    ReceiveDate,
    PayTotal,
    PaymentDate,
    AmountPayment,
    BankName,
    BankAccountName,
    BankAccountNumber,
    StatusName,
    StatusId,
    Remark3
FROM DeduplicatedData
WHERE rn = 1
ORDER BY tempCode DESC

IF OBJECT_ID('tempdb..@TempDataTmpBillingRequestResult') IS NOT NULL  DELETE FROM @TempDataTmpBillingRequestResult; 
END
GO

