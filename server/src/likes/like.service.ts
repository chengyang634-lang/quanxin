import { prisma } from "../lib/prisma";

export class LikeServiceError
  extends Error {
  constructor(
    public readonly statusCode: number,
    message: string,
  ) {
    super(message);
  }
}

async function requirePost(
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
    throw new LikeServiceError(
      404,
      "帖子不存在",
    );
  }
}

export async function getLikeStatus(
  postId: string,
  userId: string,
) {
  await requirePost(postId);

  const [
    post,
    like,
  ] = await Promise.all([
    prisma.post.findUnique({
      where: {
        id: postId,
      },

      select: {
        likeCount: true,
      },
    }),

    prisma.postLike.findUnique({
      where: {
        postId_userId: {
          postId,
          userId,
        },
      },

      select: {
        postId: true,
      },
    }),
  ]);

  if (!post) {
    throw new LikeServiceError(
      404,
      "帖子不存在",
    );
  }

  return {
    likeCount:
        post.likeCount,
    isLiked:
        like != null,
  };
}

export async function likePost(
  postId: string,
  userId: string,
) {
  await requirePost(postId);

  return prisma.$transaction(
    async (transaction) => {
      const result =
        await transaction
            .postLike
            .createMany({
          data: [
            {
              postId,
              userId,
            },
          ],

          skipDuplicates: true,
        });

      if (result.count === 1) {
        const post =
          await transaction
              .post
              .update({
            where: {
              id: postId,
            },

            data: {
              likeCount: {
                increment: 1,
              },
            },

            select: {
              authorId: true,
              likeCount: true,
            },
          });

        if (post.authorId !== userId) {
          await transaction
              .notification
              .create({
            data: {
              type: "POST_LIKE",
              recipientId:
                  post.authorId,
              actorId:
                  userId,
              postId,
            },
          });
        }

        return {
          isLiked: true,
          likeCount:
              post.likeCount,
        };
      }

      const post =
        await transaction
            .post
            .findUnique({
          where: {
            id: postId,
          },

          select: {
            likeCount: true,
          },
        });

      if (!post) {
        throw new LikeServiceError(
          404,
          "帖子不存在",
        );
      }

      return {
        isLiked: true,
        likeCount:
            post.likeCount,
      };
    },
  );
}

export async function unlikePost(
  postId: string,
  userId: string,
) {
  await requirePost(postId);

  return prisma.$transaction(
    async (transaction) => {
      const result =
        await transaction
            .postLike
            .deleteMany({
          where: {
            postId,
            userId,
          },
        });

      if (result.count === 1) {
        const post =
          await transaction
              .post
              .update({
            where: {
              id: postId,
            },

            data: {
              likeCount: {
                decrement: 1,
              },
            },

            select: {
              likeCount: true,
            },
          });

        await transaction
            .notification
            .deleteMany({
          where: {
            type:
                "POST_LIKE",
            actorId:
                userId,
            postId,
          },
        });

        return {
          isLiked: false,
          likeCount:
              post.likeCount,
        };
      }

      const post =
        await transaction
            .post
            .findUnique({
          where: {
            id: postId,
          },

          select: {
            likeCount: true,
          },
        });

      if (!post) {
        throw new LikeServiceError(
          404,
          "帖子不存在",
        );
      }

      return {
        isLiked: false,
        likeCount:
            post.likeCount,
      };
    },
  );
}