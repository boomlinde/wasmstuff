class Tapper extends AudioWorkletProcessor {
	constructor(options) {
		super()
		let memory;
		const wi = new WebAssembly.Instance(
			options.processorOptions.wasm_module,
			{
				env: {
					print: (ptr, len) => {
						let view = new Uint8Array(memory.buffer, ptr, len);
						const clone = new Uint8Array(view.length);
						clone.set(view);
						this.port.postMessage({op: "log", msg: clone});
					},
				},
			},
		);
		memory = wi.exports.memory;
		wi.exports.init();

		this.wi = wi;

		this.port.onmessage = (e) => {
			switch (e.data.op) {
			case "compile":
				const arr = new Uint8Array(wi.exports.memory.buffer, wi.exports.src_buf, 1024 * 1024);
				arr.set(e.data.src);
				wi.exports.compileAndRun(e.data.src.length);
				break;
			}
		};
	}

	process(_, outputs) {
		const output = outputs[0];
		this.wi.exports.processBuffer(sampleRate, output[0].length);
		const left = new Float32Array(
			this.wi.exports.memory.buffer,
			this.wi.exports.left,
			output[0].length,
		);
		const right = new Float32Array(
			this.wi.exports.memory.buffer,
			this.wi.exports.right,
			output[0].length,
		);
		output[0].set(left);
		output[1].set(right);

		if (this.wi.exports.snappedLeft())
			this.port.postMessage({op: "snappedLeft"});
		if (this.wi.exports.snappedRight())
			this.port.postMessage({op: "snappedRight"});
		return true;
	}
}

registerProcessor("crabvm", Tapper);
