package me.filby.neptune.runescript.ast.expr

/**
 * The type of a parameter in a parameterized string, which the client takes from the start of the parameter's name.
 */
public enum class StringParameterType(public val prefix: String) {
    INT("int"),
    LONG("long"),
    STRING("str"),
    BOOLEAN("bool"),
    ;

    public companion object {
        /**
         * Finds the type that [name] starts with, or `null` if it starts with none of them.
         */
        public fun fromName(name: String): StringParameterType? = entries.firstOrNull { name.startsWith(it.prefix) }
    }
}
