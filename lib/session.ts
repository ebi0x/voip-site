import "server-only";
import { SignJWT, jwtVerify } from "jose";
import { cookies } from "next/headers";
import { createHmac, timingSafeEqual } from "node:crypto";
import { db } from "@/lib/db";

const COOKIE_NAME = "daal_session";
const SESSION_DURATION = 60 * 60 * 24 * 7;
const AUDIENCE = "daal-customer";

const uuid =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function getSecret() {
  const secret = process.env.SESSION_SECRET;

  if (!secret || secret.length < 32) {
    throw new Error("Invalid SESSION_SECRET");
  }

  return new TextEncoder().encode(secret);
}

async function passwordVersion(id: string) {
  if (!uuid.test(id)) return null;

  const result = await db.query(
    `SELECT password_hash FROM customers
     WHERE id=$1 AND password_hash IS NOT NULL`,
    [id]
  );

  const hash = result.rows[0]?.password_hash;

  if (typeof hash !== "string") return null;

  return createHmac("sha256",getSecret())
    .update("daal-password-version:")
    .update(id)
    .update(":")
    .update(hash)
    .digest("hex");
}

export async function createSession(customerId: string, verifiedHash:string) {
  const version = createHmac("sha256",getSecret()).update("daal-password-version:").update(customerId).update(":").update(verifiedHash).digest("hex");
  const current = await passwordVersion(customerId);

  if (!current || current !== version) {
    throw new Error("Invalid customer account");
  }

  const token = await new SignJWT({
    customerId,
    pv:version
  })
    .setProtectedHeader({alg:"HS256"})
    .setAudience(AUDIENCE)
    .setIssuedAt()
    .setExpirationTime("7d")
    .sign(getSecret());

  const store = await cookies();

  store.set(COOKIE_NAME,token,{
    httpOnly:true,
    secure:process.env.NODE_ENV === "production",
    sameSite:"lax",
    path:"/",
    maxAge:SESSION_DURATION
  });
}

export async function getSessionCustomerId() {
  const store = await cookies();
  const token = store.get(COOKIE_NAME)?.value;

  if (!token) return null;

  try {
    const {payload} = await jwtVerify(token,getSecret(),{
      algorithms:["HS256"],
      audience:AUDIENCE
    });

    const id = payload.customerId;
    const pv = payload.pv;

    if (
      typeof id !== "string" ||
      !uuid.test(id) ||
      typeof pv !== "string" ||
      !/^[0-9a-f]{64}$/.test(pv)
    ) return null;

    const current = await passwordVersion(id);

    if (!current) return null;

    const valid = timingSafeEqual(
      Buffer.from(pv,"hex"),
      Buffer.from(current,"hex")
    );

    return valid ? id : null;
  } catch {
    return null;
  }
}
