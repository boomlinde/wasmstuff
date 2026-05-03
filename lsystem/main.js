const start = async () => {
	const wasm_module = await WebAssembly.compileStreaming(fetch('draw.wasm'));
	const wi = new WebAssembly.Instance(wasm_module, {});
	const lines_ptr = wi.exports.line_buf.value;

	const canvas = document.getElementById('output');
	const ctx = canvas.getContext("2d");
	ctx.fillStyle = 'rgb(190, 200, 150)';
	ctx.strokeStyle = 'rgb(20, 0, 0)';

	const iterations = document.getElementById("iterations");
	const type = document.getElementById("type");


	const draw = () => {
		const n_lines = wi.exports.draw(type.value, iterations.value);
		const membuf = wi.exports.memory.buffer;
		const line_buf = new Float32Array(membuf, lines_ptr, n_lines * 4);

		ctx.fillRect(0, 0, canvas.width, canvas.height);
		for (let i = 0; i < n_lines; i++) {
			const x1 = line_buf[i * 4 + 0] * 760 + 20;
			const y1 = line_buf[i * 4 + 1] * 760 + 20;
			const x2 = line_buf[i * 4 + 2] * 760 + 20;
			const y2 = line_buf[i * 4 + 3] * 760 + 20;

			ctx.beginPath();
			ctx.moveTo(x1, y1);
			ctx.lineTo(x2, y2);
			ctx.stroke();
		}
	};

	draw();
	iterations.oninput = draw;
	type.oninput = draw;
};
start();
