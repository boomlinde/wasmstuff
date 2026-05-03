const start = async () => {
	const canvas = document.getElementById('output');
	const ctx = canvas.getContext("2d");

	const wasm_module = await WebAssembly.compileStreaming(fetch('main.wasm'));
	const wi = new WebAssembly.Instance(wasm_module, {
		env: {
			dot: (x, y, r) => {
				ctx.beginPath();
				ctx.arc(x, y, r, 0, 2 * Math.PI);
				ctx.fill();
			},
		},
	});

	let last_t = undefined;
	const frame = (now) => {
		if (last_t === undefined) last_t = now;
		const dt = (now - last_t) / 1000;
		last_t = now;

		wi.exports.update(dt);
		requestAnimationFrame(frame);
	}

	const init = () => {
		ctx.fillStyle = '#c8d1e0';
		ctx.fillRect(0, 0, 800, 800);
		ctx.fillStyle = '#3d0921';
		wi.exports.init(Date.now());
	}

	canvas.onclick = init;
	init();
	requestAnimationFrame(frame);
};
start();
