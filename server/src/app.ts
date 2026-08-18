import express from "express";
import cors from "cors";

import { authRouter } from "./auth/auth.routes";
import { prisma } from "./lib/prisma";

export const app = express();

app.use(cors());
app.use(express.json());

app.get("/api/health", (request, response) => {
  response.json({
    success: true,
    message: "Post API is running",
  });
});

app.get("/api/users", async (request, response) => {
  const users = await prisma.user.findMany();

  response.json(users);
});

app.use(
  "/api/auth",
  authRouter,
);