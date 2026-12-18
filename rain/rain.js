class Rain extends AudioWorkletProcessor {
	constructor(options) {
		super()
		this.wasm = new WebAssembly.Instance(options.processorOptions.wasm_module, {});
		this.wasm.exports.seed(Date.now() & 0xffffffff);
	}

	process(_, outputs, parameters) {
		const channels = outputs[0];
		const amp = parameters.gain[0] * parameters.gain[0];
		for (let i = 0; i < channels[0].length; i++) {
			this.wasm.exports.process(1 / sampleRate);
			channels[0][i] = this.wasm.exports.left() * amp;
			channels[1][i] = this.wasm.exports.right() * amp;
		}
		return true;
	}

	static get parameterDescriptors() {
		return [
			{
				name: "gain",
				defaultValue: 0,
				minValue: 0,
				maxValue: 1,
				automationRate: "k-rate",
				defaultValue: 0.25,
			},
		];
	}
}

registerProcessor('rain', Rain);
