	SELECT DISTINCT
	 coi.ClaimAdmitTypeCode
	 ,co.ProductTypeId
	 ,ssspa.Code
	 ,sss.Code
	FROM ClaimOnlineV2.dbo.ClaimOnlineItem coi
		INNER JOIN ClaimOnlineV2.dbo.ClaimOnline co
			ON coi.ClaimOnLineId = co.ClaimOnLineId
		LEFT JOIN [SSSPA].[dbo].[DB_ClaimHeader] ssspa
			ON coi.ClaimCode = ssspa.Code
		LEFT JOIN [SSS].[dbo].[DB_ClaimHeader] sss
			ON coi.ClaimCode = sss.Code
	WHERE coi.ClaimAdmitTypeCode = '4001'
	--AND ssspa.Code IS NULL
	--AND sss.Code IS NULL
	AND co.ProductTypeId IN (6,26)
	--AND co.ProductTypeId NOT IN (6,26)