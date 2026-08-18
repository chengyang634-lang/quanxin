import {
  Router,
} from "express";

import { prisma } from "../lib/prisma";

import {
  requireAuth,
} from "./auth.middleware";

import {
  loginUser,
  logoutSession,
  refreshSession,
  registerUser,
} from "./auth.service";

export const authRouter =
  Router();

authRouter.post(
  "/register",
  async (request, response) => {
    try {
      const {
        username,
        email,
        password,
      } = request.body;

      if (
        typeof username !== "string" ||
        typeof email !== "string" ||
        typeof password !== "string"
      ) {
        response
            .status(400)
            .json({
          success: false,
          message:
            "注册资料格式错误",
        });

        return;
      }

      const user =
        await registerUser(
          username,
          email,
          password,
        );

      response
          .status(201)
          .json({
        success: true,
        user,
      });
    } catch (error) {
      response
          .status(400)
          .json({
        success: false,

        message:
          error instanceof Error
            ? error.message
            : "注册失败",
      });
    }
  },
);

authRouter.post(
  "/login",
  async (request, response) => {
    try {
      const {
        email,
        password,
      } = request.body;

      if (
        typeof email !== "string" ||
        typeof password !== "string"
      ) {
        response
            .status(400)
            .json({
          success: false,
          message:
            "登录资料格式错误",
        });

        return;
      }

      const result =
        await loginUser(
          email,
          password,
        );

      response.json({
        success: true,
        accessToken:
          result.accessToken,
        refreshToken:
          result.refreshToken,
        user: result.user,
      });
    } catch (error) {
      response
          .status(401)
          .json({
        success: false,

        message:
          error instanceof Error
            ? error.message
            : "登录失败",
      });
    }
  },
);

authRouter.post(
  "/refresh",
  async (request, response) => {
    try {
      const {
        refreshToken,
      } = request.body;

      if (
        typeof refreshToken !==
          "string" ||
        refreshToken.length === 0
      ) {
        response
            .status(400)
            .json({
          success: false,
          message:
            "Refresh Token 无效",
        });

        return;
      }

      const result =
        await refreshSession(
          refreshToken,
        );

      response.json({
        success: true,
        accessToken:
          result.accessToken,
        refreshToken:
          result.refreshToken,
        user:
          result.user,
      });
    } catch (error) {
      response
          .status(401)
          .json({
        success: false,

        message:
          error instanceof Error
            ? error.message
            : "登录状态已失效",
      });
    }
  },
);

authRouter.post(
  "/logout",
  async (request, response) => {
    const {
      refreshToken,
    } = request.body;

    if (
      typeof refreshToken !==
        "string" ||
      refreshToken.length === 0
    ) {
      response
          .status(400)
          .json({
        success: false,
        message:
          "Refresh Token 无效",
      });

      return;
    }

    await logoutSession(
      refreshToken,
    );

    response.json({
      success: true,
      message: "已退出登录",
    });
  },
);

authRouter.get(
  "/me",
  requireAuth,
  async (request, response) => {
    const userId =
      response.locals.userId;

    const user =
      await prisma.user.findUnique({
        where: {
          id: userId,
        },

        select: {
          id: true,
          username: true,
          email: true,
          createdAt: true,
        },
      });

    if (!user) {
      response
          .status(404)
          .json({
        success: false,
        message: "用户不存在",
      });

      return;
    }

    response.json({
      success: true,
      user,
    });
  },
);