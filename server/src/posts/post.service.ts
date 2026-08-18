import { prisma } from "../lib/prisma";

export class PostServiceError
  extends Error {
  constructor(
    public readonly statusCode: number,
    message: string,
  ) {
    super(message);
  }
}

const postSelect = {
  id: true,
  title: true,
  content: true,
  likeCount: true,
  createdAt: true,
  updatedAt: true,

  author: {
    select: {
      id: true,
      username: true,
    },
  },
} as const;

type GetPostsOptions = {
  limit: number;
  cursor?: string;
};

type DecodedPostCursor = {
  createdAt: Date;
  id: string;
};

function encodePostCursor(
  post: {
    createdAt: Date;
    id: string;
  },
) {
  const payload = JSON.stringify({
    createdAt:
      post.createdAt.toISOString(),
    id: post.id,
  });

  return Buffer
    .from(
      payload,
      "utf8",
    )
    .toString(
      "base64url",
    );
}

function decodePostCursor(
  cursor: string,
): DecodedPostCursor {
  try {
    const decoded = Buffer
      .from(
        cursor,
        "base64url",
      )
      .toString(
        "utf8",
      );

    const value = JSON.parse(
      decoded,
    ) as Record<string, unknown>;

    if (
      typeof value.id !== "string" ||
      typeof value.createdAt !==
        "string"
    ) {
      throw new Error(
        "Invalid cursor",
      );
    }

    const createdAt =
      new Date(
        value.createdAt,
      );

    if (
      Number.isNaN(
        createdAt.getTime(),
      )
    ) {
      throw new Error(
        "Invalid cursor date",
      );
    }

    return {
      id: value.id,
      createdAt,
    };
  } catch {
    throw new PostServiceError(
      400,
      "分页游标无效",
    );
  }
}

export async function createPost(
  authorId: string,
  titleInput: string,
  contentInput: string,
) {
  const title =
    titleInput.trim();

  const content =
    contentInput.trim();

  if (
    title.length === 0 ||
    content.length === 0
  ) {
    throw new Error(
      "标题和正文不能为空",
    );
  }

  return prisma.post.create({
    data: {
      title,
      content,
      authorId,
    },

    select: postSelect,
  });
}

export async function getPosts(
  options: GetPostsOptions,
) {
  const {
    limit,
    cursor,
  } = options;

  const decodedCursor =
    cursor == null
      ? null
      : decodePostCursor(
          cursor,
        );

  const rows =
    decodedCursor == null
      ? await prisma.post.findMany({
          orderBy: [
            {
              createdAt: "desc",
            },
            {
              id: "desc",
            },
          ],

          take: limit + 1,

          select: postSelect,
        })
      : await prisma.post.findMany({
          where: {
            OR: [
              {
                createdAt: {
                  lt:
                    decodedCursor
                      .createdAt,
                },
              },
              {
                createdAt:
                  decodedCursor
                    .createdAt,

                id: {
                  lt:
                    decodedCursor.id,
                },
              },
            ],
          },

          orderBy: [
            {
              createdAt: "desc",
            },
            {
              id: "desc",
            },
          ],

          take: limit + 1,

          select: postSelect,
        });

  const hasMore =
    rows.length > limit;

  const posts =
    hasMore
      ? rows.slice(
          0,
          limit,
        )
      : rows;

  const lastPost =
    posts.at(-1);

  const nextCursor =
    hasMore &&
    lastPost != null
      ? encodePostCursor(
          lastPost,
        )
      : null;

  return {
    posts,
    hasMore,
    nextCursor,
  };
}

export async function getPostById(
  postId: string,
) {
  return prisma.post.findUnique({
    where: {
      id: postId,
    },

    select: postSelect,
  });
}

export async function deletePost(
  postId: string,
  userId: string,
) {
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
    throw new Error(
      "帖子不存在",
    );
  }

  if (post.authorId !== userId) {
    throw new Error(
      "你没有权限删除这篇帖子",
    );
  }

  await prisma.post.delete({
    where: {
      id: postId,
    },
  });
}

export async function updatePost(
  postId: string,
  userId: string,
  titleInput: string,
  contentInput: string,
) {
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
    throw new Error(
      "帖子不存在",
    );
  }

  if (post.authorId !== userId) {
    throw new Error(
      "你没有权限修改这篇帖子",
    );
  }

  const title =
    titleInput.trim();

  const content =
    contentInput.trim();

  if (
    title.length === 0 ||
    content.length === 0
  ) {
    throw new Error(
      "标题和正文不能为空",
    );
  }

  return prisma.post.update({
    where: {
      id: postId,
    },

    data: {
      title,
      content,
    },

    select: postSelect,
  });
}