const start = async () => {
	const wasm_module = await WebAssembly.compileStreaming(fetch('rain.wasm'));
	const context = new AudioContext();
	await context.audioWorklet.addModule("rain.js");
	const worklet_node = new AudioWorkletNode(context, "rain", {
		numberOfInputs: 0,
		numberOfOutputs: 1,
		processorOptions: { wasm_module },
		outputChannelCount: [2],
	});
	worklet_node.connect(context.destination);
	document.querySelector("button").disabled = true;
};

document.querySelector('button').addEventListener('click', start);
