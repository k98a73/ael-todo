import { describe, expect, it } from "vitest";
import { createTodo } from "./todo";

describe("create todo", () => {
  it("rejects blank or whitespace titles", () => {
    expect(createTodo("")).toBeNull();
    expect(createTodo("   ")).toBeNull();
    expect(createTodo("\t\n")).toBeNull();
  });

  it("trims the title and fills defaults", () => {
    const todo = createTodo("  buy milk  ");
    expect(todo).not.toBeNull();
    expect(todo!.title).toBe("buy milk");
    expect(todo!.completed).toBe(false);
    expect(todo!.id).toBeTruthy();
  });
});
