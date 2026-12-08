USE [ClaimPayBack]
GO

/****** Object:  StoredProcedure [Claim].[usp_Out2ApproveMonitor_Select]    Script Date: 12/8/2026 8:54:53 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO








-- =============================================
-- Author:		Krekpon Dokkamklang
-- Create date: 2024-05-17
-- Description:	<Description,,>
-- Update By: Krekpon Mind  แก้ ClaimGroupType เป็น ClaimType
-- Update Date: 2024-05-21
-- Update By: Krekpon Mind  เพิ่ม BillingDate And ReceiveDate
-- Update Date: 2024-05-29
-- Update By: Krekpon Mind  Rework การทำงาน
-- Update Date: 2024-05-30
-- Update By: Krekpon Mind  ปรับการนับจำนวนไฟล์และยอดเงิน
-- Update Date: 2024-07-03
-- =============================================
ALTER PROCEDURE [Claim].[usp_Out2ApproveMonitor_Select]
	-- Add the parameters for the stored procedure here
	 @DateType				INT
	,@StartDate				DATETIME 
	,@EndDate				DATETIME  
	,@BillingRecieveStatusId INT  
	,@InsuranceCompanyId	INT
	,@ClaimGroupTypeId		INT
	,@IndexStart			INT				= NULL	
	,@PageSize				INT				= NULL
	,@SortField				NVARCHAR(50)	= NULL
	,@OrderType				NVARCHAR(50)	= NULL
	,@SearchDetail			NVARCHAR(50)	= NULL
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	----------------------------------------------------------
	IF @IndexStart		IS NULL    SET @IndexStart		= 0;
	IF @PageSize        IS NULL    SET @PageSize        = 10;
	IF @SearchDetail    IS NULL    SET @SearchDetail    = '';
	----------------------------------------------------------

    -- Insert statements for procedure here
	
DECLARE @TempDataTmpBillingRequestResult TABLE (
			TempCode VARCHAR(100),
			BillingRequestGroup NVARCHAR(100),
			ItemCount INT,
			AmountTotal DECIMAL(16,2),
			BillingReceiveStatusId INT,
			ClaimType	NVARCHAR(20),
			BillingDate DATE,
			CreatedDate DATE
)

INSERT INTO @TempDataTmpBillingRequestResult (
			TempCode,
			BillingRequestGroup,
			ItemCount,
			AmountTotal,
			BillingReceiveStatusId,
			ClaimType,
			BillingDate,
			CreatedDate
			) 
SELECT	tbh.TmpCode,
		tbh.BillingRequestGroupCode,
		bge.ItemCount,
		bge.totalAmount,
		tbh.BillingReceiveStatusId,
		tbh.ClaimTypeCode,
		tbh.BillingDate,
		tbh.CreatedDate

FROM TmpBillingReceiveResultHeader AS tbh
	 INNER JOIN TmpBillingRequestResult AS tbr
		ON tbh.TmpCode = tbr.TmpCode
	 INNER JOIN (
		SELECT DISTINCT 
		tbrrh.BillingRequestGroupCode
		,COUNT(tbr.BillingRequestItemCode) ItemCount
		,SUM(CASE 
			WHEN tbrrh.InsuranceCompanyId = 1120992 
			THEN tbr.AmountPayment
			ELSE tbr.CoverAmount 
			END) totalAmount
		,be.ClaimCode
		,be.ClaimHeaderGroupCode
		,be.BillingRequestItemCode
		FROM  TmpBillingReceiveResultHeader tbrrh
		INNER JOIN TmpBillingRequestResult AS tbr
			ON tbrrh.TmpCode = tbr.TmpCode
		LEFT JOIN BillingExport be
			ON tbrrh.BillingRequestGroupCode = be.BillingRequestGroupCode
		WHERE tbrrh.IsActive = 1
		GROUP BY tbrrh.BillingRequestGroupCode,be.ClaimCode,be.ClaimHeaderGroupCode,be.BillingRequestItemCode
	 ) bge -- 2024-07-03 @SearchDetail Edited
	 ON tbh.BillingRequestGroupCode = bge.BillingRequestGroupCode
WHERE   
		tbh.BillingReceiveStatusId = @BillingRecieveStatusId
	AND	( 
		  tbh.InsuranceCompanyId = @InsuranceCompanyId 
		  OR @InsuranceCompanyId IS NULL
		)
	AND (
			tbh.ClaimTypeCode = CAST(@ClaimGroupTypeId AS NVARCHAR(20)) --Krekpon Mind  แก้ ClaimGroupType เป็น ClaimType
		    OR @ClaimGroupTypeId IS NULL
		)
	AND (	
			 @DateType = 1 AND ( tbh.BillingDate >= @startDate AND tbh.BillingDate <= @endDate ) 
			 OR
			 @DateType = 2 AND ( tbh.CreatedDate >= @startDate AND tbh.CreatedDate <= @endDate)
		)
	AND ( 
		  tbh.BillingRequestGroupCode LIKE '%' + @SearchDetail + '%'
		  OR tbr.BillingRequestItemCode = @SearchDetail
		  OR bge.ClaimCode = @SearchDetail
		  OR bge.ClaimHeaderGroupCode = @SearchDetail
		  OR @SearchDetail IS NULL
		)
	
GROUP BY tbh.TmpCode,tbh.BillingRequestGroupCode,tbh.BillingReceiveStatusId,tbh.ClaimTypeCode,tbh.BillingDate,tbh.CreatedDate,bge.totalAmount,bge.ItemCount


SELECT  tbrh.TempCode					AS tempCode,
		tbrh.BillingRequestGroup AS billingRequestGroup,
		brg.InsuranceCompanyName	AS insuranceName,
		tbrh.ItemCount			 	AS amount, -- 2024-07-03 ปรับการนับจำนวนไฟล์และยอดเงิน
		tbrh.AmountTotal		AS amountTotal, -- 2024-07-03 ปรับการนับจำนวนไฟล์และยอดเงิน
		brs.BillingReceiveStatusName AS StatusName,
		tbrh.BillingReceiveStatusId	AS StatusId,
		mtc.Detail					AS ClaimType, 
		tbrh.BillingDate				AS BillingDate,
		tbrh.CreatedDate				AS ReceiveDate

FROM @TempDataTmpBillingRequestResult tbrh
LEFT JOIN BillingRequestGroup AS brg
	ON brg.BillingRequestGroupCode = tbrh.BillingRequestGroup
LEFT JOIN BillingReceiveStatus AS brs
	ON brs.BillingReceiveStatusId = tbrh.BillingReceiveStatusId
LEFT JOIN [SSS].[dbo].[MT_ClaimType] AS mtc
	ON   mtc.Code = tbrh.ClaimType


IF OBJECT_ID('tempdb..@TempDataTmpBillingRequestResult') IS NOT NULL  DELETE FROM @TempDataTmpBillingRequestResult; 
END

GO

