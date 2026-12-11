import { beforeEach, describe, expect, it } from "vitest";
import { loadTodos, saveTodos } from "./storage";
import type { Todo } from "../types";

const store = new Map<string, string>();
const localStorageStub = {
  getItem: (key: string) => store.get(key) ?? null,
  setItem: (key: string, value: string) => void store.set(key, value),
  removeItem: (key: string) => void store.delete(key),
  clear: () => store.clear(),
};

Object.defineProperty(globalThis, "localStorage", { value: localStorageStub });

const todo = (overrides: Partial<Todo> = {}): Todo => ({
  id: crypto.randomUUID(),
  title: "task",
  completed: false,
  createdAt: Date.now(),
  ...overrides,
});

beforeEach(() => store.clear());

describe("todos persist roundtrip", () => {
  it("restores exactly what was saved", () => {
    const todos = [todo({ title: "a" }), todo({ title: "b", completed: true })];
    saveTodos(todos);
    expect(loadTodos()).toEqual(todos);
  });

  it("returns empty list when nothing is stored", () => {
    expect(loadTodos()).toEqual([]);
  });

  it("returns empty list on corrupted JSON", () => {
    store.set("ael-todo:todos:v1", "{broken");
    expect(loadTodos()).toEqual([]);
  });

  it("drops entries that do not match the Todo shape", () => {
    const valid = todo();
    store.set(
      "ael-todo:todos:v1",
      JSON.stringify([valid, { id: 1 }, null, "x", { ...valid, completed: "yes" }]),
    );
    expect(loadTodos()).toEqual([valid]);
  });
});
