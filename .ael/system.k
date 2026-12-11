import ael
import ael.impl
import ael.ref

ael.Component("core") {
    title = "Core"
    statement = "Starter root component."
}

impl.Bind(ref.component("core")) {
    owns = [impl.glob("src/**"), impl.glob("vite.config.ts")]
}
