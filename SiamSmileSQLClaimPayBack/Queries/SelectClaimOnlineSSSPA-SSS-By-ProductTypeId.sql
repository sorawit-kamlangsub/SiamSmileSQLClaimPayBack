	SELECT DISTINCT
	 coi.ClaimAdmitTypeCode
	 ,co.ProductTypeId
	 ,ssspa.Code ssspaCode
	 ,sss.Code   sssCode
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
	--AND co.ProductTypeId IN (6,26)
	AND co.ProductTypeId NOT IN (6,26)


SELECT
    coi.ApplicationCode AS MainIndex
    ,co.ProductTypeId
    ,coi.ClaimCode
    ,coi.ClaimAdmitTypeCode
    ,doc.DocumentId
    ,doc.DocumentTypeId
    ,doc.DocumentCode
FROM [dbo].ClaimHeaderGroupImportDetail cid
INNER JOIN [ClaimOnlineV2].[dbo].ClaimOnlineItem coi
    ON cid.ClaimCode = coi.ClaimCode
INNER JOIN [ClaimOnlineV2].[dbo].ClaimOnline co
    ON coi.ClaimOnLineId = co.ClaimOnLineId
INNER JOIN [ClaimOnlineV2].[dbo].[Document] doc
    ON coi.ClaimOnLineItemId = doc.ClaimOnLineItemId
WHERE cid.IsActive = 1
    AND coi.IsActive = 1
    AND doc.IsActive = 1
    AND cid.ClaimHeaderGroupCode = 'AGAO-441-69120014-0'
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
    );
