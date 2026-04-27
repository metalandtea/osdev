# errors.asm
## Basic Information
Errors.asm holds all the error information, as well as various instructions to print debug and error information through various drivers, primarily the terminal and COM1 port. (see [serialdriver.md](../drivers/serialdriver.md) and [textdriver.md](../drivers/textdriver.md) if needed)

### Dependencies
While it has no necessary dependenies, it is dependent on each library for their particular use cases. For example, if you wanted to print debug information to the terminal, the text driver is required. You do not need these to create debug information through the library, but you will have to create your own logic.

### 