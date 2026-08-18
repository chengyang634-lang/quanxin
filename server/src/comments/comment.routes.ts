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
  CommentServiceError,
  createComment,
  deleteComment,
  getComments,
} from "./comment.service";

export const commentRouter =
  Router();

function handleCommentError(
  error: unknown,
  response: Response,
) {
  if (
    error instanceof CommentServiceError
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

commentRouter.get(
  "/post/:postId",
  async (request, response) => {
    try {
      const postId =
        request.params.postId;

      if (typeof postId !== "string") {
        response
          .status(400)
          .json({
            success: false,
            message: "帖子 ID 无效",
          });

        return;
      }

      const comments =
        await getComments(postId);

      response.json({
        success: true,
        comments,
      });
    } catch (error) {
      handleCommentError(
        error,
        response,
      );
    }
  },
);

commentRouter.post(
  "/post/:postId",
  requireAuth,
  async (request, response) => {
    try {
      const postId =
        request.params.postId;

      if (typeof postId !== "string") {
        response
          .status(400)
          .json({
            success: false,
            message: "帖子 ID 无效",
          });

        return;
      }

      const userId =
        response.locals.userId;

      const {
        content,
      } = request.body;

      if (
        typeof content !== "string"
      ) {
        response
          .status(400)
          .json({
            success: false,
            message:
              "评论内容格式错误",
          });

        return;
      }

      const comment =
        await createComment(
          postId,
          userId,
          content,
        );

      response
        .status(201)
        .json({
          success: true,
          comment,
        });
    } catch (error) {
      handleCommentError(
        error,
        response,
      );
    }
  },
);

commentRouter.delete(
  "/:id",
  requireAuth,
  async (request, response) => {
    try {
      const commentId =
        request.params.id;

      if (
        typeof commentId !== "string"
      ) {
        response
          .status(400)
          .json({
            success: false,
            message:
              "评论 ID 无效",
          });

        return;
      }

      const userId =
        response.locals.userId;

      await deleteComment(
        commentId,
        userId,
      );

      response.json({
        success: true,
      });
    } catch (error) {
      handleCommentError(
        error,
        response,
      );
    }
  },
);