



build:
	slangc src/shader/2dSdf.slang -target spirv -fvk-use-scalar-layout -entry computeMain -stage compute -o src/spv/2dSdf.comp.spv

run:
	odin run src/main