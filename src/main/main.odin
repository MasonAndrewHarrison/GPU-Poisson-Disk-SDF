package main
import "core:log"

main :: proc() {
    
    context.logger = log.create_console_logger()
    defer log.destroy_console_logger(context.logger)

    program, ok := programInit("GPU Poisson Disk SDF")
    if !ok do return
    defer programClose(&program)

    programLoop(&program)
}
