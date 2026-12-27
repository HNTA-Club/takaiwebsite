import { defineCollection } from "astro:content";
import { file } from "astro/loaders";
import { z } from "astro/zod";

const board = defineCollection({
  loader: file("src/data/board.yaml"),
  schema: z.object({
    members: z.array(
      z.object({
        name: z.string(),
        role: z.string(),
      }),
    ),
  }),
});

export const collections = { board };
