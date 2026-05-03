
const main = async () => {
	let memory = null;
	let context;
	let worklet_node;
	let current_left = undefined;
	let current_right = undefined;
	let ltime = 0;
	let rtime = 0;
	const output = document.getElementById('output');
	const input = document.getElementById('input');
	const crab = document.getElementById('crab');
	const playbutton = document.getElementById('play');
	const snip_time = 100;

	const crabAnim = (left, right) => {
		if (left === current_left && right === current_right) return;
		let left_arm = "(_ ";
		if (left) left_arm = "() ";
		let right_arm = " _)";
		if (right) right_arm = " ()";
		crab.textContent = ("  " +
			left_arm +
			"     " +
			right_arm +
			"\n   \\__,_,__/\n  /(   .   )\\\n  \\\\'-___-'//\n"
		);
	};

	const frame = () => {
		const now = Date.now();
		const r_elapsed = now - rtime;
		const l_elapsed = now - ltime;
		crabAnim(l_elapsed < 100, r_elapsed < 100);
		requestAnimationFrame(frame);
	};

	requestAnimationFrame(frame);

	const compileAndPlay = async () => {
		if (!context) {
			context = new AudioContext();
			await context.audioWorklet.addModule("crabvm.js");
			worklet_node = new AudioWorkletNode(context, "crabvm", {
				numberOfInputs: 0,
				numberOfOutputs: 1,
				outputChannelCount: [2],
				processorOptions: { wasm_module },
			});
			worklet_node.port.onmessage = (e) => {
				switch (e.data.op) {
					case "log": {
						const str = new TextDecoder().decode(e.data.msg);
						output.value += str + "\n";
						output.scrollTop = output.scrollHeight;
						break;
					}
					case "snappedLeft":
						ltime = Date.now();
						break;
					case "snappedRight":
						rtime = Date.now();
						break;
				}
			}
			worklet_node.connect(context.destination);
		}
		const utf = new TextEncoder().encode(input.value);
		worklet_node.port.postMessage({ op: "compile", src: utf });
	};

	const wasm_module = await WebAssembly.compileStreaming(fetch('main.wasm'));
	playbutton.onclick = compileAndPlay;
	input.onkeydown = async (e) => {
		if (e.key === "Enter" && e.shiftKey) compileAndPlay();
	};
};
main();
