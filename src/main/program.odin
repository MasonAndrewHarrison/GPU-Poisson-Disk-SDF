package main

import SDL "vendor:sdl3"
import "core:fmt"
import "../vendor/gpu"

FRAMES_IN_FLIGHT :: 3

Program :: struct {
    window: ^SDL.Window,
    event:  SDL.Event,
    windowSize: [2]i32,
    running: bool,
    resized: bool,
    frameSemaphore: gpu.Semaphore,
    nextFrame: u64,
    computeShader: gpu.Shader,

}

programInit :: proc(title: cstring) -> (program: Program, ok: bool) {

    if !SDL.Init({.VIDEO}) {
        fmt.eprintln("SDL.Init failed:", SDL.GetError())
        return program, false
    }

    program.window = SDL.CreateWindow(title, 1280, 720, {.FULLSCREEN, .HIGH_PIXEL_DENSITY, .VULKAN})
    if program.window == nil {
        fmt.eprintln("SDL.CreateWindow failed:", SDL.GetError())
        SDL.Quit()
        return program, false
    }

    SDL.SyncWindow(program.window)
    SDL.GetWindowSizeInPixels(program.window, &program.windowSize.x, &program.windowSize.y)

    if !gpu.init() {
        fmt.eprintln("gpu.init failed")
        SDL.DestroyWindow(program.window)
        SDL.Quit()
        return program, false
    }
    program.computeShader = gpu.shader_create_compute(#load("../spv/2dSdf.comp.spv", []u32), 8, 8, 1)
    gpu.swapchain_create_from_sdl(program.window, FRAMES_IN_FLIGHT)
    
    program.frameSemaphore = gpu.semaphore_create(0)
    program.nextFrame = 1
    program.resized = true

    program.running = true
    return program, true
}

programLoop :: proc(program: ^Program) {
    for program.running {

        for SDL.PollEvent(&program.event) {
            #partial switch program.event.type {
            case .QUIT:
                program.running = false
            case .KEY_DOWN:
                if program.event.key.key == SDL.K_ESCAPE do program.running = false
            case .WINDOW_PIXEL_SIZE_CHANGED:
                program.windowSize = {program.event.window.data1, program.event.window.data2}
                program.resized = true            
            }
        }
        drawFrame(program)
    }
}

programClose :: proc(program: ^Program) {
    gpu.wait_idle()
    gpu.shader_destroy(program.computeShader)
    gpu.semaphore_destroy(program.frameSemaphore)
    gpu.cleanup()

    SDL.DestroyWindow(program.window)
    SDL.Quit()
}