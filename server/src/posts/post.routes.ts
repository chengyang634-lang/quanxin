import {
  Router,
} from "express";

import {
  requireAuth,
} from "../auth/auth.middleware";

import {
  createPost,
  deletePost,
  getPostById,
  getPosts,
  updatePost,
} from "./post.service";

export const postRouter = Router();

postRouter.get(
  "/",
  async (_request, response) => {
    try {
      const posts =
        await getPosts();

      response.json({
        success: true,
        posts,
      });
    } catch (error) {
      console.error(error);

      response
        .status(500)
        .json({
          success: false,
          message: "获取帖子失败",
        });
    }
  },
);

postRouter.get(
  "/:id",
  async (request, response) => {
    try {
      const postId =
        request.params.id;

      if (
        typeof postId !== "string"
      ) {
        response
          .status(400)
          .json({
            success: false,
            message: "帖子 ID 无效",
          });

        return;
      }

      const post =
        await getPostById(postId);

      if (!post) {
        response
          .status(404)
          .json({
            success: false,
            message: "帖子不存在",
          });

        return;
      }

      response.json({
        success: true,
        post,
      });
    } catch (error) {
      console.error(error);

      response
        .status(500)
        .json({
          success: false,
          message: "获取帖子失败",
        });
    }
  },
);

postRouter.post(
  "/",
  requireAuth,
  async (request, response) => {
    try {
      const userId =
        response.locals.userId;

      const {
        title,
        content,
      } = request.body;

      if (
        typeof title !== "string" ||
        typeof content !== "string"
      ) {
        response
          .status(400)
          .json({
            success: false,
            message: "帖子资料格式错误",
          });

        return;
      }

      const post =
        await createPost(
          userId,
          title,
          content,
        );

      response
        .status(201)
        .json({
          success: true,
          post,
        });
    } catch (error) {
      response
        .status(400)
        .json({
          success: false,

          message:
            error instanceof Error
              ? error.message
              : "发布帖子失败",
        });
    }
  },
);

postRouter.delete(
  "/:id",
  requireAuth,
  async (request, response) => {
    try {
      const postId =
        request.params.id;

      if (
        typeof postId !== "string"
      ) {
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

      await deletePost(
        postId,
        userId,
      );

      response.json({
        success: true,
        message: "帖子已删除",
      });
    } catch (error) {
      response
        .status(400)
        .json({
          success: false,

          message:
            error instanceof Error
              ? error.message
              : "删除帖子失败",
        });
    }
  },
);

postRouter.patch(
  "/:id",
  requireAuth,
  async (request, response) => {
    try {
      const postId =
        request.params.id;

      if (
        typeof postId !== "string"
      ) {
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
        title,
        content,
      } = request.body;

      if (
        typeof title !== "string" ||
        typeof content !== "string"
      ) {
        response
          .status(400)
          .json({
            success: false,
            message: "帖子资料格式错误",
          });

        return;
      }

      const post =
        await updatePost(
          postId,
          userId,
          title,
          content,
        );

      response.json({
        success: true,
        post,
      });
    } catch (error) {
      response
        .status(400)
        .json({
          success: false,

          message:
            error instanceof Error
              ? error.message
              : "修改帖子失败",
        });
    }
  },
);