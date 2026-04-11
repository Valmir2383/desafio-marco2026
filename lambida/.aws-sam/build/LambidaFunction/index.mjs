export const handler = async (event) => {
  const bucketName = event.Records[0].s3.bucket.name;
  const objectKey = decodeURIComponent(event.Records[0].s3.object.key.replace(/\+/g, ' '));

  console.log(`Bucket: ${bucketName}`);
  console.log(`Objeto: ${objectKey}`);

  return {
    statusCode: 200,
    body: JSON.stringify({ bucket: bucketName, key: objectKey }),
  };
};
