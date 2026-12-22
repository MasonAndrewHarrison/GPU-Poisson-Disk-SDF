package main

import "../vendor/gpu"

drawFrame :: proc(program: ^Program) {
    if program.nextFrame > FRAMES_IN_FLIGHT {
        gpu.semaphore_wait(program.frameSemaphore, program.nextFrame - FRAMES_IN_FLIGHT)
    }

    size := [2]u32{u32(program.windowSize.x), u32(program.windowSize.y)}
    if program.resized {
        gpu.swapchain_resize(size)
        program.resized = false
    }

    swapchain := gpu.swapchain_acquire_next()
    if swapchain == {} {
        gpu.swapchain_resize(size)
        return
    }

    commands := gpu.commands_begin(.Main)
    gpu.cmd_begin_render_pass(commands, {
        color_attachments = {
            { texture = swapchain, clear_color = {0.1, 0.1, 0.15, 1.0} },
        },
    })
    gpu.cmd_end_render_pass(commands)
    gpu.cmd_add_signal_semaphore(commands, program.frameSemaphore, program.nextFrame)
    gpu.queue_submit(.Main, {commands})

    gpu.swapchain_present(.Main, program.frameSemaphore, program.nextFrame)
    program.nextFrame += 1
}