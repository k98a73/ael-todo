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
    uses = [ael.Use(ref.component("store")) { purpose = "Reads todo state and dispatches CRUD mutations." }]
    forbids = [ael.Forbid(ref.component("core")) { reason = "Presentation components must not reach into the app shell." }]
}

ael.Component("store") {
    title = "Todo store"
    statement = "Owns the todo collection: CRUD operations and localStorage persistence."
    forbids = [ael.Forbid(ref.component("ui")) { reason = "Domain state must stay independent of rendering." }]
    preserves = [ref.invariant("todos_persist_roundtrip")]
}

ael.State(ref.component("store"), "todos") {
    form = "store"
    persistence = "disk"
    access = "owner_only"
    concurrency = "single_owner"
    title = "Todo collection"
    statement = "The ordered list of todos, mirrored to localStorage under a versioned key."
}

ael.Invariant("todos_persist_roundtrip") {
    category = "consistency"
    title = "Todos survive reload"
    statement = "Every mutation is serialized to localStorage so a page reload restores the same todo list."
    scope = [ref.component("store")]
}

impl.Bind(ref.component("core")) {
    owns = [
        impl.glob("vite.config.ts"),
        impl.glob("src/main.tsx"),
        impl.glob("src/App.tsx"),
        impl.glob("src/vite-env.d.ts"),
    ]
}

impl.Bind(ref.component("ui")) {
    owns = [impl.glob("src/components/**")]
}

impl.Bind(ref.component("store")) {
    owns = [
        impl.glob("src/hooks/**"),
        impl.glob("src/lib/**"),
        impl.glob("src/types.ts"),
    ]
}
