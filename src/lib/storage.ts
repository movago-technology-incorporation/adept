import {
  S3Client,
  PutObjectCommand,
  GetObjectCommand,
  ListObjectsV2Command,
  DeleteObjectsCommand,
  DeleteObjectCommand,
} from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";

// Bucket name comes from the environment so an existing R2 bucket can keep its
// name; falls back to the original "assets".
export const BUCKET_NAME = process.env.R2_BUCKET || "assets";

export const s3 = new S3Client({
  endpoint: process.env.AWS_ENDPOINT_URL_S3,
  // Cloudflare R2 only accepts the literal region "auto"; anything else fails
  // the request signature.
  region: process.env.AWS_REGION || "auto",
  credentials: {
    accessKeyId: process.env.AWS_ACCESS_KEY_ID || "",
    secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY || "",
  },
  forcePathStyle: true,
});

export async function uploadObject(
  key: string,
  body: Buffer | Uint8Array | string,
  contentType = "application/octet-stream"
) {
  const command = new PutObjectCommand({
    Bucket: BUCKET_NAME,
    Key: key,
    Body: body,
    ContentType: contentType,
  });
  return await s3.send(command);
}

export async function getObjectSignedUrl(key: string, expiresIn = 3600) {
  const command = new GetObjectCommand({
    Bucket: BUCKET_NAME,
    Key: key,
  });
  return await getSignedUrl(s3, command, { expiresIn });
}

export async function listObjects(prefix = "") {
  const command = new ListObjectsV2Command({
    Bucket: BUCKET_NAME,
    Prefix: prefix,
  });
  const res = await s3.send(command);
  return res.Contents || [];
}

/** Deletes every object under a prefix (e.g. a client's folder). Returns the count removed. */
export async function deleteObjectsByPrefix(prefix: string) {
  if (!prefix || prefix === "/" || !prefix.endsWith("/")) throw new Error("Refusing to delete without a folder prefix");
  let removed = 0;
  let token: string | undefined;
  do {
    const page = await s3.send(new ListObjectsV2Command({ Bucket: BUCKET_NAME, Prefix: prefix, ContinuationToken: token }));
    const keys = (page.Contents ?? []).map((o) => ({ Key: o.Key! }));
    if (keys.length) {
      await s3.send(new DeleteObjectsCommand({ Bucket: BUCKET_NAME, Delete: { Objects: keys, Quiet: true } }));
      removed += keys.length;
    }
    token = page.IsTruncated ? page.NextContinuationToken : undefined;
  } while (token);
  return removed;
}

/** Streams a stored file (served through the app's own /api/files route, never a storage URL). */
export async function getObjectStream(key: string) {
  const res = await s3.send(new GetObjectCommand({ Bucket: BUCKET_NAME, Key: key }));
  return { body: res.Body!.transformToWebStream(), contentType: res.ContentType || "application/octet-stream", length: res.ContentLength };
}

/** Reads a stored file into memory (e.g. to attach it to an email). */
export async function getObjectBuffer(key: string) {
  const res = await s3.send(new GetObjectCommand({ Bucket: BUCKET_NAME, Key: key }));
  return Buffer.from(await res.Body!.transformToByteArray());
}

export async function deleteObject(key: string) {
  await s3.send(new DeleteObjectCommand({ Bucket: BUCKET_NAME, Key: key }));
}
