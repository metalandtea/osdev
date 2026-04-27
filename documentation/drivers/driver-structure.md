# Library Structure

## Basic Information
The Kernel Depends on various libraries for each task. These libraries include interrupts as well as general functions. These functions are often wrappers of the interrupts to make them more useful.

Every kernel module can be assumed to be dependent on the `errors.asm` module for functioning, unless otherwise stated. (ex: `manicpanic.asm` has no external dependencies to avoid corruption.)

Kernel Modules consist of two types of entry points: general entry and gate entry. A general entry uses the global stack (defined [__macros\__.md](PHOLDER)) to preserve registers according to [the ABI](../abi.md). However, gate entries follow the [interrupts.md](../interrupts/interrupts.md) file.

Still, the basic premise is that interrupts preserve all registers but general entry points only push and pop preserved registers according to the ABI.

## General Entry
A general entry is often wrapped in a macro. The actual entry is depicted in code as `__internal__<entry_name>`. This is the core functionality of the entry. `<entry_name>` in this case would be the macro associated with it. As an example:

```nasm
%macro dummy_write 1
    push %1
    call __internal__dummy_write
%endmacro

;Dummy write function (NOTE: doesn't actually exist)
__internal__dummy_write:
SFRAME
.start:
    mov eax, [ebp + 8]
    ...
.done:
SFRAME_END 1
```

Here, the internal dummy write entry sets up a stack frame using `SFRAME` and `SFRAME_END <#of args>`. These macros are found in `__macros__.asm`. They simply preserve the registers according to the ABI and switch the ebp to esp, making a stack frame. You can also choose to do this manually. The macros just expand to lists of commands.

These are the Macros expanded:

```nasm
%macro SFRAME 0
    push ebp
    mov ebp, esp

    ;store reserved stuff
    push ebx
    push edi
    push esi
%endmacro

%macro SFRAME_END 1
    pop esi
    pop edi
    pop ebx
    pop ebp

    %assign __ret__bytes %1 * ARG_SIZE 
    ret __ret__bytes
%endmacro
```