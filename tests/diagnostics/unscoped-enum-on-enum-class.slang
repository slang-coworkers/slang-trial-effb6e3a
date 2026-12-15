//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):-target hlsl -stage compute -entry main
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):-target hlsl -stage compute -entry main -std 2025
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):-target hlsl -stage compute -entry main -std 2026
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):-target hlsl -stage compute -entry main -unscoped-enum

// `[UnscopedEnum]` specifies an unscoped enumeration while `enum class` specifies a
// scoped one, so writing both is an error on every language version.

[UnscopedEnum]
/*CHECK:
 ^^^^^^^^^^^^ error E32007
 ^^^^^^^^^^^^ '[UnscopedEnum]' cannot be combined with 'enum class'
*/
enum class TestEnum
/*CHECK:
     ^^^^^ 'class' specifies a scoped enumeration
*/
{
    Value1,
    Value2,
}

struct Outer
{
    [UnscopedEnum]
/*CHECK:
     ^^^^^^^^^^^^ error E32007
     ^^^^^^^^^^^^ '[UnscopedEnum]' cannot be combined with 'enum class'
*/
    enum class Nested
/*CHECK:
         ^^^^^ 'class' specifies a scoped enumeration
*/
    {
        A,
    }
}

[UnscopedEnum]
/*CHECK:
 ^^^^^^^^^^^^ error E32007
 ^^^^^^^^^^^^ '[UnscopedEnum]' cannot be combined with 'enum class'
*/
enum class GenericEnum<T>
/*CHECK:
     ^^^^^ 'class' specifies a scoped enumeration
*/
{
    B,
}

[UnscopedEnum]
/*CHECK:
 ^^^^^^^^^^^^ error E32007
 ^^^^^^^^^^^^ '[UnscopedEnum]' cannot be combined with 'enum class'
*/
enum class
/*CHECK:
     ^^^^^ 'class' specifies a scoped enumeration
*/
{
    C,
}

// The variable shares the modifiers of the enum, but the conflict is reported only once.
[UnscopedEnum] enum class InlineEnum { H } inlineValue;
/*CHECK:
 ^^^^^^^^^^^^ error E32007
 ^^^^^^^^^^^^ '[UnscopedEnum]' cannot be combined with 'enum class'
                    ^^^^^ 'class' specifies a scoped enumeration
*/

// The attribute takes no arguments.
[UnscopedEnum(1)]
/*CHECK:
 ^^^^^^^^^^^^ error E39999
 ^^^^^^^^^^^^ too many arguments to call (got 1, expected 0)
*/
enum WithArgument
{
    G,
}

// Each of these specifies the scope at most once, so none is diagnosed.
[UnscopedEnum]
enum PlainUnscoped
{
    D,
}

enum class PlainScoped
{
    E,
}

enum class
{
    F,
}

RWStructuredBuffer<TestEnum> output;

[numthreads(1,1,1)]
void main(uint3 threadId : SV_DispatchThreadId)
{
    output[0] = TestEnum.Value1;
    output[1] = TestEnum.Value2;
}
