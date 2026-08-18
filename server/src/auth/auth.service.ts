import bcrypt from "bcrypt";

import { prisma } from "../lib/prisma";

import {
  createAccessToken,
  createRefreshToken,
  createRefreshTokenExpiresAt,
  hashRefreshToken,
} from "./token.service";

const publicUserSelect = {
  id: true,
  username: true,
  email: true,
  createdAt: true,
} as const;

export async function registerUser(
  usernameInput: string,
  emailInput: string,
  password: string,
) {
  const username =
    usernameInput.trim();

  const email = emailInput
    .trim()
    .toLowerCase();

  const existingUser =
    await prisma.user.findFirst({
      where: {
        OR: [
          {
            username,
          },
          {
            email,
          },
        ],
      },
    });

  if (existingUser) {
    throw new Error(
      "用户名或邮箱已经存在",
    );
  }

  const passwordHash =
    await bcrypt.hash(
      password,
      12,
    );

  const user =
    await prisma.user.create({
      data: {
        username,
        email,
        passwordHash,
      },

      select: publicUserSelect,
    });

  return user;
}

export async function loginUser(
  emailInput: string,
  password: string,
) {
  const email = emailInput
    .trim()
    .toLowerCase();

  const user =
    await prisma.user.findUnique({
      where: {
        email,
      },
    });

  if (!user) {
    throw new Error(
      "邮箱或密码错误",
    );
  }

  const passwordMatches =
    await bcrypt.compare(
      password,
      user.passwordHash,
    );

  if (!passwordMatches) {
    throw new Error(
      "邮箱或密码错误",
    );
  }

  const accessToken =
    createAccessToken(user.id);

  const refreshToken =
    createRefreshToken();

  await prisma.refreshToken.create({
    data: {
      tokenHash:
        hashRefreshToken(
          refreshToken,
        ),

      userId: user.id,

      expiresAt:
        createRefreshTokenExpiresAt(),
    },
  });

  return {
    accessToken,
    refreshToken,

    user: {
      id: user.id,
      username: user.username,
      email: user.email,
      createdAt: user.createdAt,
    },
  };
}

export async function refreshSession(
  refreshTokenInput: string,
) {
  const tokenHash =
    hashRefreshToken(
      refreshTokenInput,
    );

  const storedToken =
    await prisma.refreshToken.findUnique({
      where: {
        tokenHash,
      },

      select: {
        id: true,
        userId: true,
        expiresAt: true,
        revokedAt: true,

        user: {
          select:
            publicUserSelect,
        },
      },
    });

  const now = new Date();

  if (
    !storedToken ||
    storedToken.revokedAt != null ||
    storedToken.expiresAt <= now
  ) {
    throw new Error(
      "Refresh Token 无效或已过期",
    );
  }

  const newRefreshToken =
    createRefreshToken();

  const newTokenHash =
    hashRefreshToken(
      newRefreshToken,
    );

  const newExpiresAt =
    createRefreshTokenExpiresAt();

  await prisma.$transaction(
    async (transaction) => {
      const revoked =
        await transaction
            .refreshToken
            .updateMany({
          where: {
            id: storedToken.id,
            revokedAt: null,
          },

          data: {
            revokedAt: now,
          },
        });

      if (revoked.count !== 1) {
        throw new Error(
          "Refresh Token 无效",
        );
      }

      await transaction
          .refreshToken
          .create({
        data: {
          tokenHash:
            newTokenHash,

          userId:
            storedToken.userId,

          expiresAt:
            newExpiresAt,
        },
      });
    },
  );

  const accessToken =
    createAccessToken(
      storedToken.userId,
    );

  return {
    accessToken,
    refreshToken:
      newRefreshToken,
    user: storedToken.user,
  };
}

export async function logoutSession(
  refreshTokenInput: string,
) {
  const tokenHash =
    hashRefreshToken(
      refreshTokenInput,
    );

  await prisma.refreshToken.updateMany({
    where: {
      tokenHash,
      revokedAt: null,
    },

    data: {
      revokedAt: new Date(),
    },
  });
}