package main

main :: proc() {
    program, ok := programInit("GPU Poisson Disk SDF")
    if !ok do return
    defer programClose(&program)

    programLoop(&program)
}
