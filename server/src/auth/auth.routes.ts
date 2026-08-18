import {
  Router,
} from "express";

import {
  loginUser,
  registerUser,
} from "./auth.service";

export const authRouter = Router();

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
        response.status(400).json({
          success: false,
          message: "注册资料格式错误",
        });

        return;
      }

      const user = await registerUser(
        username,
        email,
        password,
      );

      response.status(201).json({
        success: true,
        user,
      });
    } catch (error) {
      response.status(400).json({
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
        response.status(400).json({
          success: false,
          message: "登录资料格式错误",
        });

        return;
      }

      const result = await loginUser(
        email,
        password,
        );

        response.json({
        success: true,
        accessToken: result.accessToken,
        user: result.user,
        });
    } catch (error) {
      response.status(401).json({
        success: false,
        message:
          error instanceof Error
            ? error.message
            : "登录失败",
      });
    }
  },
);