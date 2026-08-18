import cors from "cors";
import express from "express";

import {
  authRouter,
} from "./auth/auth.routes";

import {
  commentRouter,
} from "./comments/comment.routes";

import {
  likeRouter,
} from "./likes/like.routes";

import {
  notificationRouter,
} from "./notifications/notification.routes";

import {
  postRouter,
} from "./posts/post.routes";

export const app = express();

app.use(cors());

app.use(
  express.json(),
);

app.get(
  "/api/health",
  (_request, response) => {
    response.json({
      success: true,
      message: "OK",
    });
  },
);

app.use(
  "/api/auth",
  authRouter,
);

app.use(
  "/api/posts",
  postRouter,
);

app.use(
  "/api/comments",
  commentRouter,
);

app.use(
  "/api/likes",
  likeRouter,
);

app.use(
  "/api/notifications",
  notificationRouter,
);