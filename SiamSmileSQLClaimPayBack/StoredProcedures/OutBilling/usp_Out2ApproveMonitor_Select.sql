USE [ClaimPayBack]
GO
/****** Object:  StoredProcedure [Claim].[usp_Out2ApproveMonitor_Select]    Script Date: 12/15/2026 2:26:20 PM ******/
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
-- Update By: Bunchuai chaiket (ปรับให้สามารถเปิดรายการหน้า Monitor ได้ เนื่องจากมีข้อมูลมาก และมีการเรียกใช้ table ที่ไม่จำเป็นออก)
-- Update Date: 2026-12-15 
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


	---- test ----
	--DECLARE 
	--@DateType					INT				= 2
	--,@StartDate					DATETIME 		= '2026-12-12'
	--,@EndDate					DATETIME  		= '2026-12-12'
	--,@BillingRecieveStatusId	INT  			= 2
	--,@InsuranceCompanyId		INT				= NULL
	--,@ClaimGroupTypeId			INT				= NULL
	--,@IndexStart				INT				= 1	
	--,@PageSize					INT				= 10
	--,@SortField					NVARCHAR(50)	= NULL
	--,@OrderType					NVARCHAR(50)	= NULL
	--,@SearchDetail				NVARCHAR(50)	= NULL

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
			,SUM(
				CASE WHEN tbrrh.InsuranceCompanyId = 1120992 THEN tbr.AmountPayment
				ELSE tbr.CoverAmount 
				END
			) totalAmount
			,tbrrh.TmpCode
		FROM  TmpBillingReceiveResultHeader tbrrh
			INNER JOIN TmpBillingRequestResult AS tbr
				ON tbrrh.TmpCode = tbr.TmpCode
			LEFT JOIN dbo.BillingRequestGroup bg
				ON tbrrh.BillingRequestGroupCode = bg.BillingRequestGroupCode
		WHERE tbrrh.IsActive = 1
			AND bg.IsActive	 = 1
			AND tbr.IsValid = 1
		GROUP BY tbrrh.BillingRequestGroupCode,tbrrh.TmpCode
	) bge -- 2024-07-03 @SearchDetail Edited
			 ON tbh.TmpCode = bge.TmpCode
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
		 @SearchDetail IS NOT NULL
		 AND  
		    (
				LEFT(@SearchDetail, 3) = N'BQI'
				AND
				tbr.BillingRequestItemCode = @SearchDetail 	
			)
		  OR
			(
				LEFT(@SearchDetail, 2) = N'CL'
				AND EXISTS
				(
					SELECT 1
					FROM dbo.ClaimHeaderGroupImportDetail AS chgid
						INNER JOIN dbo.BillingRequestItem bi
							ON chgid.ClaimHeaderGroupImportDetailId = bi.ClaimHeaderGroupImportDetailId
					WHERE chgid.ClaimCode = @SearchDetail
					AND bi.BillingRequestItemCode = tbr.BillingRequestItemCode
				)
			)
		  OR tbh.BillingRequestGroupCode LIKE '%' + @SearchDetail + '%'
		  OR @SearchDetail IS NULL
		  --OR bge.ClaimCode = @SearchDetail
		  --OR bge.ClaimHeaderGroupCode = @SearchDetail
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

