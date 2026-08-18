import {
  Router,
} from "express";

import type {
  Response,
} from "express";

import {
  requireAuth,
} from "../auth/auth.middleware";

import {
  getLikeStatus,
  LikeServiceError,
  likePost,
  unlikePost,
} from "./like.service";

export const likeRouter =
  Router();

function handleLikeError(
  error: unknown,
  response: Response,
) {
  if (
    error instanceof LikeServiceError
  ) {
    response
      .status(error.statusCode)
      .json({
        success: false,
        message: error.message,
      });

    return;
  }

  console.error(error);

  response
    .status(500)
    .json({
      success: false,
      message: "服务器内部错误",
    });
}

likeRouter.get(
  "/post/:postId",
  requireAuth,
  async (request, response) => {
    try {
      const postId =
        request.params.postId;

      if (
        typeof postId !== "string"
      ) {
        response
          .status(400)
          .json({
            success: false,
            message:
              "帖子 ID 无效",
          });

        return;
      }

      const userId =
        response.locals.userId;

      const result =
        await getLikeStatus(
          postId,
          userId,
        );

      response.json({
        success: true,
        ...result,
      });
    } catch (error) {
      handleLikeError(
        error,
        response,
      );
    }
  },
);

likeRouter.post(
  "/post/:postId",
  requireAuth,
  async (request, response) => {
    try {
      const postId =
        request.params.postId;

      if (
        typeof postId !== "string"
      ) {
        response
          .status(400)
          .json({
            success: false,
            message:
              "帖子 ID 无效",
          });

        return;
      }

      const userId =
        response.locals.userId;

      const result =
        await likePost(
          postId,
          userId,
        );

      response.json({
        success: true,
        ...result,
      });
    } catch (error) {
      handleLikeError(
        error,
        response,
      );
    }
  },
);

likeRouter.delete(
  "/post/:postId",
  requireAuth,
  async (request, response) => {
    try {
      const postId =
        request.params.postId;

      if (
        typeof postId !== "string"
      ) {
        response
          .status(400)
          .json({
            success: false,
            message:
              "帖子 ID 无效",
          });

        return;
      }

      const userId =
        response.locals.userId;

      const result =
        await unlikePost(
          postId,
          userId,
        );

      response.json({
        success: true,
        ...result,
      });
    } catch (error) {
      handleLikeError(
        error,
        response,
      );
    }
  },
);