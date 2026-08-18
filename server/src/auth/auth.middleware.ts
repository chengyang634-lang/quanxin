import type {
  NextFunction,
  Request,
  Response,
} from "express";

import {
  verifyAccessToken,
} from "./token.service";

export function requireAuth(
  request: Request,
  response: Response,
  next: NextFunction,
) {
  const authorization =
    request.headers.authorization;

  if (
    !authorization ||
    !authorization.startsWith("Bearer ")
  ) {
    response.status(401).json({
      success: false,
      message: "未登录",
    });

    return;
  }

  const token = authorization.slice(
    "Bearer ".length,
  );

  try {
    const userId =
      verifyAccessToken(token);

    response.locals.userId =
      userId;

    next();
  } catch {
    response.status(401).json({
      success: false,
      message: "登录状态无效或已过期",
    });
  }
}