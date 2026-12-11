import { useState } from "react";
import type { Todo } from "../types";

type Props = {
  todo: Todo;
  onToggle: (id: string) => void;
  onUpdate: (id: string, title: string) => void;
  onDelete: (id: string) => void;
};

export function TodoItem({ todo, onToggle, onUpdate, onDelete }: Props) {
  const [editing, setEditing] = useState(false);
  const [draft, setDraft] = useState(todo.title);

  const commit = () => {
    if (draft.trim() && draft !== todo.title) {
      onUpdate(todo.id, draft);
    }
    setEditing(false);
  };

  return (
    <li className={`todo-item${todo.completed ? " completed" : ""}`}>
      <input
        type="checkbox"
        checked={todo.completed}
        onChange={() => onToggle(todo.id)}
        aria-label="完了を切り替え"
      />
      {editing ? (
        <input
          className="todo-edit"
          value={draft}
          onChange={(e) => setDraft(e.target.value)}
          onBlur={commit}
          onKeyDown={(e) => {
            if (e.key === "Enter") commit();
            if (e.key === "Escape") {
              setDraft(todo.title);
              setEditing(false);
            }
          }}
          autoFocus
        />
      ) : (
        <span
          className="todo-title"
          onDoubleClick={() => {
            setDraft(todo.title);
            setEditing(true);
          }}
        >
          {todo.title}
        </span>
      )}
      {!editing && (
        <button
          className="edit"
          onClick={() => {
            setDraft(todo.title);
            setEditing(true);
          }}
        >
          編集
        </button>
      )}
      <button className="delete" onClick={() => onDelete(todo.id)}>
        削除
      </button>
    </li>
  );
}
