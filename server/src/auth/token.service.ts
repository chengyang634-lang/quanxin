import jwt from "jsonwebtoken";

const accessSecret =
  process.env.JWT_ACCESS_SECRET;

if (!accessSecret) {
  throw new Error(
    "JWT_ACCESS_SECRET 没有配置",
  );
}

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