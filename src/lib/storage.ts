import type { Todo } from "../types";

const STORAGE_KEY = "ael-todo:todos:v1";

export function loadTodos(): Todo[] {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return [];
    const parsed: unknown = JSON.parse(raw);
    if (!Array.isArray(parsed)) return [];
    // @ael-label todo-shape-guard
    return parsed.filter(
      (t): t is Todo =>
        typeof t === "object" &&
        t !== null &&
        typeof (t as Todo).id === "string" &&
        typeof (t as Todo).title === "string" &&
        typeof (t as Todo).completed === "boolean" &&
        typeof (t as Todo).createdAt === "number",
    );
  } catch {
    return [];
  }
}

export function saveTodos(todos: Todo[]): void {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(todos));
  } catch {
    // Persist is best-effort: a full or blocked localStorage loses the change on reload.
  }
}
