import type { Todo } from "../types";

export function createTodo(title: string): Todo | null {
  const trimmed = title.trim();
  if (!trimmed) return null;
  return { id: crypto.randomUUID(), title: trimmed, completed: false, createdAt: Date.now() };
}
