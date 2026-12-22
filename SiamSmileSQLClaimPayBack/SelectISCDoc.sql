SELECT DISTINCT
 docIndexData.DocumentIndexData
 ,docIndex.DocumentIndexName
 ,docList.DocumentListName
 ,docType.DocumentTypeName
 ,attment.S3IsUploaded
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
'CLPA691200009271'
,'CLPA691000015885'
,'CLPA691200003573'
,'CLPA691200004991'
,'CLPA691200000476'
,'CLPA691100008340'
,'CLPA691100008550'
,'CLPA691100016970'
)