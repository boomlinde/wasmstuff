(async () => {
	const slider = document.querySelector("#gain");
	const button = document.querySelector("button");

	const wasm_module = await WebAssembly.compileStreaming(fetch("rain.wasm"));

	let node;
	let gain;
	let context;

	button.addEventListener("click", async () => {
		button.disabled = true;
		context = new AudioContext();
		await context.audioWorklet.addModule("rain.js");
		node = new AudioWorkletNode(context, "rain", {
			numberOfInputs: 0,
			numberOfOutputs: 1,
			processorOptions: { wasm_module },
			outputChannelCount: [2],
		});
		gain = node.parameters.get("gain");
		gain.value = slider.value;
		node.connect(context.destination);
	});

	slider.addEventListener("input", async () => {
		if (gain !== undefined) gain.value = slider.value;
	});
})();
