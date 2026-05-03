class WasmAudio extends AudioWorkletProcessor {
  constructor(options) {
    super();
    const wi = new WebAssembly.Instance(
      options.processorOptions.wasm_module,
      {},
    );
    wi.exports.init(Date.now());

    this.wi = wi;

  }

  process(_, outputs, parameters) {
    const output = outputs[0];

    const ptr = this.wi.exports.processBuffer(
      sampleRate,
      output[0].length,
		parameters.cutoff[0],
		parameters.q[0],
    );
    const res = new Float32Array(
      this.wi.exports.memory.buffer,
      ptr,
      output[0].length,
    );
    output[0].set(res);

    return true;
  }

  static get parameterDescriptors() {
    return [
      {
        name: "cutoff",
        defaultValue: 0,
        minValue: 0,
        maxValue: 5,
        automationRate: "k-rate",
      },
      {
        name: "q",
        defaultValue: 0.5,
        minValue: 0,
        maxValue: 0.999,
        automationRate: "k-rate",
      },
    ];
  }
}

registerProcessor("wasm_audio", WasmAudio);
