import { useEffect, useState } from "react";
import { loadTodos, saveTodos } from "../lib/storage";
import { createTodo } from "../lib/todo";
import type { Todo } from "../types";

export function useTodos() {
  const [todos, setTodos] = useState<Todo[]>(loadTodos);

  useEffect(() => {
    saveTodos(todos);
  }, [todos]);

  const addTodo = (title: string) => {
    const todo = createTodo(title);
    if (!todo) return;
    setTodos((prev) => [...prev, todo]);
  };

  const updateTodo = (id: string, title: string) => {
    const trimmed = title.trim();
    if (!trimmed) return;
    setTodos((prev) => prev.map((t) => (t.id === id ? { ...t, title: trimmed } : t)));
  };

  const toggleTodo = (id: string) => {
    setTodos((prev) => prev.map((t) => (t.id === id ? { ...t, completed: !t.completed } : t)));
  };

  const deleteTodo = (id: string) => {
    setTodos((prev) => prev.filter((t) => t.id !== id));
  };

  return { todos, addTodo, updateTodo, toggleTodo, deleteTodo };
}
