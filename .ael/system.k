import ael
import ael.impl
import ael.ref

ael.Component("core") {
    title = "Core"
    statement = "Application shell: entrypoint, root composition and build config."
}

ael.Component("ui") {
    title = "UI"
    statement = "Presentational React components for the todo list; renders state and forwards user intents."
    uses = [ael.Use(ref.component("store")) {
        purpose = "Reads todo state and dispatches CRUD mutations."
        via = [ref.interface("todo_store_api")]
    }]
    forbids = [ael.Forbid(ref.component("core")) { reason = "Presentation components must not reach into the app shell." }]
}

ael.Component("store") {
    title = "Todo store"
    statement = "Owns the todo collection: CRUD operations and localStorage persistence."
    runtime = "react_hook"
    implements = [ref.interface("todo_store_api")]
    forbids = [ael.Forbid(ref.component("ui")) { reason = "Domain state must stay independent of rendering." }]
    preserves = [
        ref.invariant("todos_persist_roundtrip"),
        ref.invariant("no_blank_titles"),
    ]
}

ael.Interface("todo_store_api") {
    mechanism = "api"
    compatibility = "internal: free to change as long as store and ui change together"
    title = "Todo store API"
    statement = "The useTodos hook surface consumed by ui: a todos snapshot plus add, update, toggle and delete callbacks."
    preserves = [ref.invariant("todos_persist_roundtrip")]
}

ael.State(ref.component("store"), "todos") {
    form = "store"
    persistence = "disk"
    access = "owner_only"
    concurrency = "single_owner"
    title = "Todo collection"
    statement = "The ordered list of todos, mirrored to localStorage under the versioned key ael-todo:todos:v1."
    preserves = [ref.invariant("todos_persist_roundtrip")]
}

ael.Operation(ref.component("store"), "restore") {
    title = "Restore todos"
    statement = "Initializes the in-memory list from localStorage on hook mount."
    reads = [ref.component("store").state("todos")]
    post = ["State equals the stored list, or an empty list when the payload is missing or corrupted."]
    errors = {
        corrupted_payload = "Malformed JSON or wrong-shaped entries degrade to an empty list instead of crashing the app."
    }
}

ael.Operation(ref.component("store"), "mutate") {
    title = "Mutate todos"
    statement = "add, update, toggle and delete: the only writers of the todo collection."
    writes = [ref.component("store").state("todos")]
    pre = ["add and update require a title that is non-empty after trimming."]
    post = ["The in-memory list reflects the mutation and a persist pass is scheduled."]
    preserves = [ref.invariant("no_blank_titles")]
}

ael.Operation(ref.component("store"), "persist") {
    title = "Persist todos"
    statement = "Serializes the todo collection to localStorage after every mutation."
    reads = [ref.component("store").state("todos")]
    effects = ["io"]
    post = ["localStorage under ael-todo:todos:v1 mirrors the in-memory list."]
    preserves = [ref.invariant("todos_persist_roundtrip")]
}

ael.Invariant("todos_persist_roundtrip") {
    category = "consistency"
    title = "Todos survive reload"
    statement = "Every mutation is serialized to localStorage so a page reload restores the same todo list."
    scope = [ref.component("store")]
    assumes = [ref.assumption("localstorage_writable")]
}

ael.Invariant("no_blank_titles") {
    category = "consistency"
    title = "No blank titles"
    statement = "The todo collection never contains a title that is empty or whitespace-only."
    scope = [ref.component("store").state("todos")]
}

ael.Assumption("localstorage_writable") {
    title = "localStorage is writable"
    statement = "localStorage.setItem accepts writes and stays within quota."
    if_broken = "Mutations apply in memory but are lost on reload; the persist operation fails silently."
}

ael.Assumption("uuid_collision_free") {
    title = "UUIDs do not collide"
    statement = "crypto.randomUUID never returns the same id twice in practice."
    if_broken = "update, toggle or delete may silently target the wrong todo."
}

ael.Decision("localstorage_persistence") {
    title = "Persist todos in localStorage"
    statement = "Todos are stored in synchronous localStorage under a versioned key."
    rationale = "The data set is a small flat list for a single user; synchronous storage keeps the store simple and testable without async plumbing."
    rejected_alternatives = {
        backend_service = "No server exists in this repo; it would add auth, network failure modes and hosting cost for a single-user list."
        indexeddb = "Async API and schema migrations outweigh the tiny record size."
        in_memory_only = "Loses every todo on reload, defeating the app's purpose."
    }
    governs = [ref.component("store").state("todos"), ref.component("store").operation("persist")]
    assumes = [ref.assumption("localstorage_writable")]
}

impl.Bind(ref.component("core")) {
    owns = [
        impl.glob("vite.config.ts", purpose="Vite build configuration."),
        impl.glob("src/main.tsx", purpose="React root mount."),
        impl.glob("src/App.tsx", purpose="Root composition of ui and store."),
        impl.glob("src/vite-env.d.ts", purpose="Vite client type declarations."),
    ]
    code = [impl.symbol("App", purpose="Root component wiring store to ui.")]
}

impl.Bind(ref.component("ui")) {
    owns = [impl.glob("src/components/**", purpose="Presentational components.")]
    code = [
        impl.symbol("TodoForm", purpose="New-todo input and submit."),
        impl.symbol("TodoList", purpose="Renders the todo collection."),
        impl.symbol("TodoItem", purpose="Single row: toggle, inline edit, delete."),
    ]
}

impl.Bind(ref.component("store")) {
    owns = [
        impl.glob("src/hooks/**", purpose="React state hooks owning mutations."),
        impl.glob("src/lib/**", purpose="Pure domain logic and persistence."),
        impl.glob("src/types.ts", purpose="Todo record type."),
    ]
}

impl.Bind(ref.interface("todo_store_api")) {
    code = [impl.symbol("useTodos", purpose="Hook exposing the whole store surface.")]
}

impl.Bind(ref.component("store").state("todos")) {
    code = [impl.file("src/hooks/useTodos.ts", purpose="useState holds the in-memory todo collection.")]
}

impl.Bind(ref.component("store").operation("restore")) {
    code = [
        impl.symbol("loadTodos", purpose="Reads and validates the stored payload."),
        impl.label("todo-shape-guard", purpose="Drops entries that do not match the Todo shape."),
    ]
}

impl.Bind(ref.component("store").operation("mutate")) {
    code = [impl.symbol("useTodos", purpose="add, update, toggle, delete entry points.")]
}

impl.Bind(ref.component("store").operation("persist")) {
    code = [impl.symbol("saveTodos", purpose="Serializes the collection to localStorage.")]
}

impl.Bind(ref.invariant("todos_persist_roundtrip")) {
    verified_by = [
        impl.symbol("todos_persist_roundtrip::restores_exactly_what_was_saved", purpose="Save-then-load round trip."),
        impl.symbol("todos_persist_roundtrip::returns_empty_list_on_corrupted_json", purpose="Corrupted storage does not crash restore."),
    ]
}

impl.Bind(ref.invariant("no_blank_titles")) {
    verified_by = [impl.symbol("create_todo::rejects_blank_or_whitespace_titles", purpose="Blank titles never enter the collection.")]
}
