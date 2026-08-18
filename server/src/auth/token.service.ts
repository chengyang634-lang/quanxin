import "dotenv/config";

import {
  createHash,
  randomBytes,
} from "node:crypto";

import jwt from "jsonwebtoken";

function getAccessSecret(): string {
  const value =
    process.env.JWT_ACCESS_SECRET;

  if (!value) {
    throw new Error(
      "JWT_ACCESS_SECRET 没有配置",
    );
  }

  return value;
}

const accessSecret =
  getAccessSecret();

const refreshTokenLifetimeMs =
  30 * 24 * 60 * 60 * 1000;

export function createAccessToken(
  userId: string,
) {
  return jwt.sign(
    {},
    accessSecret,
    {
      subject: userId,
      expiresIn: "15m",
    },
  );
}

export function verifyAccessToken(
  token: string,
) {
  const payload = jwt.verify(
    token,
    accessSecret,
  );

  if (
    typeof payload === "string" ||
    typeof payload.sub !== "string"
  ) {
    throw new Error(
      "Token 无效",
    );
  }

  return payload.sub;
}

export function createRefreshToken() {
  return randomBytes(64)
    .toString("hex");
}

export function hashRefreshToken(
  refreshToken: string,
) {
  return createHash("sha256")
    .update(refreshToken)
    .digest("hex");
}

export function createRefreshTokenExpiresAt() {
  return new Date(
    Date.now() +
      refreshTokenLifetimeMs,
  );
}