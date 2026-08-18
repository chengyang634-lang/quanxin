import { prisma } from "../lib/prisma";

export class NotificationServiceError
  extends Error {
  constructor(
    public readonly statusCode: number,
    message: string,
  ) {
    super(message);
  }
}

const notificationSelect = {
  id: true,
  type: true,
  readAt: true,
  createdAt: true,

  actor: {
    select: {
      id: true,
      username: true,
    },
  },

  post: {
    select: {
      id: true,
      title: true,
    },
  },

  comment: {
    select: {
      id: true,
      content: true,
    },
  },
} as const;

export async function getNotifications(
  userId: string,
) {
  return prisma.notification.findMany({
    where: {
      recipientId:
          userId,
    },

    orderBy: {
      createdAt: "desc",
    },

    select:
      notificationSelect,
  });
}

export async function getUnreadCount(
  userId: string,
) {
  return prisma.notification.count({
    where: {
      recipientId:
          userId,
      readAt: null,
    },
  });
}

export async function markNotificationRead(
  notificationId: string,
  userId: string,
) {
  const result =
    await prisma.notification.updateMany({
      where: {
        id:
          notificationId,
        recipientId:
          userId,
      },

      data: {
        readAt:
          new Date(),
      },
    });

  if (result.count === 0) {
    throw new NotificationServiceError(
      404,
      "通知不存在",
    );
  }
}

export async function markAllNotificationsRead(
  userId: string,
) {
  await prisma.notification.updateMany({
    where: {
      recipientId:
          userId,
      readAt: null,
    },

    data: {
      readAt:
          new Date(),
    },
  });
}