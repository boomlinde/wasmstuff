class Rain extends AudioWorkletProcessor {
	constructor(options) {
		super()
		this.wasm = new WebAssembly.Instance(options.processorOptions.wasm_module, {});
		this.wasm.exports.seed(Date.now() & 0xffffffff);
	}

	process(_, outputs) {
		const channels = outputs[0];
		for (let i = 0; i < channels[0].length; i++) {
			this.wasm.exports.process(1 / sampleRate);
			channels[0][i] = this.wasm.exports.left();
			channels[1][i] = this.wasm.exports.right();
		}
		return true;
	}
}

registerProcessor('rain', Rain);
