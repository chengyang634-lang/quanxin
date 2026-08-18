import { prisma } from "../lib/prisma";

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

export async function getPosts() {
  return prisma.post.findMany({
    orderBy: {
      createdAt: "desc",
    },

    select: postSelect,
  });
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