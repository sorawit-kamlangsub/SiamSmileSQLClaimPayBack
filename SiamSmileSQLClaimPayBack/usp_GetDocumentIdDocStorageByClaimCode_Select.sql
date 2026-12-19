USE [ClaimPayBack]
GO

/****** Object:  StoredProcedure [dbo].[usp_GetDocumentIdDocStorageByClaimCode_Select]    Script Date: 12/15/2026 1:30:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


---- =============================================
---- Author:		Sorawit kamlangsub
---- Create date: 2026-11-14
--/* 
--   Update date: 2026-11-15 Sorawit Kamlangsub เพิ่ม #temp ของ BillingRequestGroupId เพื่อเอาไป
--				หาเลขเคลมแทนการับเลเคลมจาก input ตรงๆ ป้องกันข้อจำกัดการรับเลขเคลมที่มากเกินไป
--*/
---- Description:	For Get DocStorage Data By ClaimCode
---- =============================================
ALTER PROCEDURE [dbo].[usp_GetDocumentIdDocStorageByClaimCode_Select] 
/* Add the parameters for the stored procedure here
 comment if not receive parameter*/
	@ClaimCodes NVARCHAR(MAX)
AS
BEGIN
--/*SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.*/
	SET NOCOUNT ON;
-----------------------------------

	/*
	ClaimAdmitTypeCode
	Code	CodeGroup_id	Detail
	4000	2000			Dead Claim ทั่วไป(D) (PH)
	4001	2000			Dead Claim อุบัติเหตุ(D) (PH)
	4005	4000			ชดเชย สูญเสียอวัยวะ
	4006	4000			เสียชีวิต อุบัติเหตุทั่วไป (PA)
	4006_2	4000			เสียชีวิต อุบัติเหตุ ฆาตกรรม - MC (PA)
	4007	4000			เสียชีวิต โรคทั่วไป (PA)
	4008	4000			ทุพพลภาพ (PA)
	5001	2000			สูญเสียอวัยวะ/ทุพพลภาพ (อุบัติเหตุทั่วไป) (PH)
	5002	2000			สูญเสียอวัยวะ/ทุพพลภาพ (อุบัติเหตุจักรยานยนต์) (PH)
	*/

	--DECLARE @ClaimCodes NVARCHAR(MAX) = 'CLPA691100033063,CLPA691100034151,CLPA691200002749';

	DECLARE @FirstClaimCode nvarchar(max) =
		LTRIM(RTRIM(LEFT(@ClaimCodes, CHARINDEX(N',', @ClaimCodes + N',') - 1)));

	-- top 1
	SELECT DISTINCT
		i.BillingRequestGroupId
	INTO #temp
	FROM [dbo].func_SplitStringToTable(@FirstClaimCode,',') t
		INNER JOIN [dbo].ClaimHeaderGroupImportDetail cid
			ON t.Element = cid.ClaimCode
		INNER JOIN [dbo].ClaimHeaderGroupImport ci
			ON cid.ClaimHeaderGroupImportId = ci.ClaimHeaderGroupImportId
		INNER JOIN dbo.BillingRequestItem i 
			ON cid.ClaimHeaderGroupImportDetailId = i.ClaimHeaderGroupImportDetailId
	WHERE cid.IsActive = 1
	AND ci.ClaimHeaderGroupImportStatusId = 3
	AND ci.IsActive = 1
		AND i.IsActive = 1


	-- select รายการ claim ที่ต้อง
	SELECT 
		coi.ApplicationCode	MainIndex
		,coi.ClaimCode
		,coi.ClaimAdmitTypeCode
		,doc.DocumentId
		,doc.DocumentTypeId	
		,doc.DocumentCode

	FROM dbo.BillingRequestGroup g
	 INNER JOIN dbo.BillingRequestItem i 
	  ON g.BillingRequestGroupId = i.BillingRequestGroupId
	 INNER JOIN #temp t
		ON g.BillingRequestGroupId = t.BillingRequestGroupId
	 LEFT JOIN dbo.ClaimHeaderGroupImportDetail d 
	  ON i.ClaimHeaderGroupImportDetailId = d.ClaimHeaderGroupImportDetailId
	 INNER JOIN [ClaimOnlineV2].[dbo].ClaimOnlineItem coi
	  ON d.ClaimCode = coi.ClaimCode
	 INNER JOIN [ClaimOnlineV2].[dbo].[Document] doc
	  ON coi.ClaimOnLineItemId = doc.ClaimOnLineItemId
	INNER JOIN [ClaimOnlineV2].[dbo].ClaimOnline co
		ON coi.ClaimOnLineId = co.ClaimOnLineId

	--FROM [dbo].ClaimHeaderGroupImportDetail cid
	--INNER JOIN [ClaimOnlineV2].[dbo].ClaimOnlineItem coi
	--	ON cid.ClaimCode = coi.ClaimCode
	--LEFT JOIN (
	--	SELECT *
	--	FROM [ClaimOnlineV2].[dbo].[Document]
	--	WHERE IsActive = 1
	--) doc
	--	ON coi.ClaimOnLineItemId = doc.ClaimOnLineItemId 
	--INNER JOIN dbo.BillingRequestItem bri 
	--	ON cid.ClaimHeaderGroupImportDetailId = bri.ClaimHeaderGroupImportDetailId
	--INNER JOIN #temp t 
	--	ON bri.BillingRequestGroupId = t.BillingRequestGroupId 
	WHERE d.IsActive = 1 
		AND g.IsActive = 1
		AND i.IsActive = 1
		AND coi.IsActive = 1
		AND doc.IsActive = 1 
		AND
		(
			(
				co.ProductTypeId = 6 -- PH
				AND coi.ClaimAdmitTypeCode IN
				(
					'4000',
					'4001',
					'5001',
					'5002'
				)
			)
			OR
			(
				co.ProductTypeId = 26 -- PA
				AND coi.ClaimAdmitTypeCode IN
				(
					'4005',
					'4006',
					'4006_2',
					'4007',
					'4008'
				)
			)
		)

	IF OBJECT_ID('tempdb..#temp') IS NOT NULL  DROP TABLE #temp;

	-- PH
	--SELECT TOP 1000 * FROM [dbo].[SM_Code] WHERE [CodeGroup_id] LIKE N'%4000%'
	--PA
	--SELECT TOP 1000 * FROM [dbo].[MT_ClaimAdmitType]

END
GO

