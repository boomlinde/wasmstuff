const main = () => {
  let startstop = document.getElementById("startstop");
  let running = false;

  const start = async () => {
    const wasm_module = await WebAssembly.compileStreaming(fetch("audio.wasm"));
    const context = new AudioContext();
    await context.audioWorklet.addModule("wasm_audio_wrapper.js");
    const worklet_node = new AudioWorkletNode(context, "wasm_audio", {
      numberOfInputs: 0,
      numberOfOutputs: 1,
      processorOptions: { wasm_module },
    });

    worklet_node.connect(context.destination);

    for (const [name, param] of worklet_node.parameters.entries()) {
      const control = document.getElementById(name);
      param.setValueAtTime(parseFloat(control.value), context.currentTime);
      control.addEventListener("input", () => {
        param.setValueAtTime(parseFloat(control.value), context.currentTime);
      });
    }
  };

  startstop.onclick = async () => {
    startstop.disabled = true;
    if (!running) {
      running = true;
      await start();
      return;
    }
  };
};
main();
