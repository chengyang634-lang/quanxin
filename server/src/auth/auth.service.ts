import bcrypt from "bcrypt";

import { prisma } from "../lib/prisma";

import {
  createAccessToken,
} from "./token.service";

export async function registerUser(
  usernameInput: string,
  emailInput: string,
  password: string,
) {
  const username = usernameInput.trim();
  const email = emailInput.trim().toLowerCase();

  const existingUser = await prisma.user.findFirst({
    where: {
      OR: [
        { username },
        { email },
      ],
    },
  });

  if (existingUser) {
    throw new Error("用户名或邮箱已经存在");
  }

  const passwordHash = await bcrypt.hash(
    password,
    12,
  );

  const user = await prisma.user.create({
    data: {
      username,
      email,
      passwordHash,
    },

    select: {
      id: true,
      username: true,
      email: true,
      createdAt: true,
    },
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

  return {
    accessToken,

    user: {
      id: user.id,
      username: user.username,
      email: user.email,
      createdAt: user.createdAt,
    },
  };
}