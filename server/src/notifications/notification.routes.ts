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
  getNotifications,
  getUnreadCount,
  markAllNotificationsRead,
  markNotificationRead,
  NotificationServiceError,
} from "./notification.service";

export const notificationRouter =
  Router();

function handleNotificationError(
  error: unknown,
  response: Response,
) {
  if (
    error instanceof
    NotificationServiceError
  ) {
    response
      .status(error.statusCode)
      .json({
        success: false,
        message:
          error.message,
      });

    return;
  }

  console.error(error);

  response
    .status(500)
    .json({
      success: false,
      message:
        "服务器内部错误",
    });
}

notificationRouter.get(
  "/",
  requireAuth,
  async (_request, response) => {
    try {
      const userId =
        response.locals.userId;

      const notifications =
        await getNotifications(
          userId,
        );

      response.json({
        success: true,
        notifications,
      });
    } catch (error) {
      handleNotificationError(
        error,
        response,
      );
    }
  },
);

notificationRouter.get(
  "/unread-count",
  requireAuth,
  async (_request, response) => {
    try {
      const userId =
        response.locals.userId;

      const unreadCount =
        await getUnreadCount(
          userId,
        );

      response.json({
        success: true,
        unreadCount,
      });
    } catch (error) {
      handleNotificationError(
        error,
        response,
      );
    }
  },
);

notificationRouter.patch(
  "/read-all",
  requireAuth,
  async (_request, response) => {
    try {
      const userId =
        response.locals.userId;

      await markAllNotificationsRead(
        userId,
      );

      response.json({
        success: true,
      });
    } catch (error) {
      handleNotificationError(
        error,
        response,
      );
    }
  },
);

notificationRouter.patch(
  "/:id/read",
  requireAuth,
  async (request, response) => {
    try {
      const notificationId =
        request.params.id;

      if (
        typeof notificationId !==
        "string"
      ) {
        response
          .status(400)
          .json({
            success: false,
            message:
              "通知 ID 无效",
          });

        return;
      }

      const userId =
        response.locals.userId;

      await markNotificationRead(
        notificationId,
        userId,
      );

      response.json({
        success: true,
      });
    } catch (error) {
      handleNotificationError(
        error,
        response,
      );
    }
  },
);