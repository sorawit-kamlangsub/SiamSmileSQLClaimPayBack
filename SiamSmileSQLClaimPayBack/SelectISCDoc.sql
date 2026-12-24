SELECT DISTINCT
 docIndexData.DocumentIndexData ClaimCode
 --,docIndex.DocumentIndexName
 --,docList.DocumentListName
 --,docType.DocumentTypeName
 --,attment.S3IsUploaded
 ,attment.S3Bucket
 ,attment.S3Key
FROM ISC_SmileDoc.dbo.DocumentIndexData docIndexData
LEFT JOIN ISC_SmileDoc.dbo.DocumentIndex docIndex
	ON docIndexData.DocumentIndexID = docIndex.DocumentIndexID
LEFT JOIN ISC_SmileDoc.dbo.Document doc
	ON docIndexData.DocumentID = doc.DocumentID
LEFT JOIN ISC_SmileDoc.dbo.DocumentList docList
	ON doc.DocumentListID = docList.DocumentListID
LEFT JOIN ISC_SmileDoc.dbo.DocumentType docType
	ON docList.DocumentTypeID = docType.DocumentTypeID
LEFT JOIN ISC_SmileDoc.dbo.Attachment attment
	ON docIndexData.DocumentID = attment.DocumentID
WHERE docIndexData.DocumentIndexData IN
(
'CL6906000161'
)