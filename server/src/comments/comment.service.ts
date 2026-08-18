import { prisma } from "../lib/prisma";

export class CommentServiceError
  extends Error {
  constructor(
    public readonly statusCode: number,
    message: string,
  ) {
    super(message);
  }
}

const commentSelect = {
  id: true,
  content: true,
  postId: true,
  createdAt: true,
  updatedAt: true,

  author: {
    select: {
      id: true,
      username: true,
    },
  },
} as const;

export async function createComment(
  postId: string,
  authorId: string,
  contentInput: string,
) {
  const content =
    contentInput.trim();

  if (content.length === 0) {
    throw new CommentServiceError(
      400,
      "评论内容不能为空",
    );
  }

  if (content.length > 2000) {
    throw new CommentServiceError(
      400,
      "评论不能超过 2000 个字符",
    );
  }

  const post =
    await prisma.post.findUnique({
      where: {
        id: postId,
      },

      select: {
        id: true,
        authorId: true,
      },
    });

  if (!post) {
    throw new CommentServiceError(
      404,
      "帖子不存在",
    );
  }

  return prisma.$transaction(
    async (transaction) => {
      const comment =
        await transaction.comment.create({
          data: {
            content,
            postId,
            authorId,
          },

          select: commentSelect,
        });

      if (post.authorId !== authorId) {
        await transaction.notification.create({
          data: {
            type: "POST_COMMENT",
            recipientId:
                post.authorId,
            actorId:
                authorId,
            postId,
            commentId:
                comment.id,
          },
        });
      }

      return comment;
    },
  );
}

export async function getComments(
  postId: string,
) {
  const post =
    await prisma.post.findUnique({
      where: {
        id: postId,
      },

      select: {
        id: true,
      },
    });

  if (!post) {
    throw new CommentServiceError(
      404,
      "帖子不存在",
    );
  }

  return prisma.comment.findMany({
    where: {
      postId,
    },

    orderBy: {
      createdAt: "asc",
    },

    select: commentSelect,
  });
}

export async function deleteComment(
  commentId: string,
  userId: string,
) {
  const comment =
    await prisma.comment.findUnique({
      where: {
        id: commentId,
      },

      select: {
        id: true,
        authorId: true,
      },
    });

  if (!comment) {
    throw new CommentServiceError(
      404,
      "评论不存在",
    );
  }

  if (comment.authorId !== userId) {
    throw new CommentServiceError(
      403,
      "你没有权限删除这条评论",
    );
  }

  await prisma.comment.delete({
    where: {
      id: commentId,
    },
  });
}