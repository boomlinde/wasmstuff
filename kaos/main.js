const start = async () => {
	const wasm_module = await WebAssembly.compileStreaming(fetch('draw.wasm'));
	const wi = new WebAssembly.Instance(wasm_module, {});

	const x_ptr = wi.exports.x_buf.value;
	const y_ptr = wi.exports.y_buf.value;

	const canvas = document.getElementById('output');
	const ctx = canvas.getContext("2d");

	const corners_slider = document.getElementById('corners');
	const ratio_slider = document.getElementById('ratio');
	const iterations_slider = document.getElementById('iterations');
	const concaveness_slider = document.getElementById('concaveness');
	const opacity_slider = document.getElementById('opacity');
	const animate_checkbox = document.getElementById('animate');

	const updateHash = () => {
		window.location.hash = '#' + ([
			corners_slider.value,
			ratio_slider.value,
			iterations_slider.value,
			concaveness_slider.value,
			opacity_slider.value,
			animate_checkbox.checked,
		]).join();
	}

	const getHash = () => {
		if (!window.location.hash) return;
		let checked = 'false';
		[
			corners_slider.value,
			ratio_slider.value,
			iterations_slider.value,
			concaveness_slider.value,
			opacity_slider.value,
			checked,
		] = window.location.hash.substring(1).split(',');
		animate_checkbox.checked = checked === 'true';
	}

	const draw = () => {
		const corners = corners_slider.value;
		const ratio = ratio_slider.value;
		const iterations = iterations_slider.value;
		const concaveness = concaveness_slider.value;
		const opacity = opacity_slider.value;
		const animate = animate_checkbox.checked;

		wi.exports.update(
			corners,
			ratio,
			concaveness,
			iterations,
			!animate,
		);

		const membuf = wi.exports.memory.buffer;
		const xs = new Float32Array(membuf, x_ptr, iterations);
		const ys = new Float32Array(membuf, y_ptr, iterations);

		ctx.fillStyle = 'rgb(200, 200, 200)';
		ctx.fillRect(0, 0, canvas.width, canvas.height);
		ctx.fillStyle = 'rgba(0, 0, 0, ' + opacity + ')';

		for (let i = 0; i < iterations; i++) {
			ctx.beginPath();
			ctx.arc(xs[i] * canvas.width, ys[i] * canvas.height, 2, 0, 2 * Math.PI);
			ctx.fill();
		}
	};

	const change = () => {
		if (!animate_checkbox.checked) draw();
	}

	corners_slider.oninput = change;
	corners_slider.onchange = updateHash;
	ratio_slider.oninput = change;
	ratio_slider.onchange = updateHash;
	iterations_slider.oninput = change;
	iterations_slider.onchange = updateHash;
	concaveness_slider.oninput = change;
	concaveness_slider.onchange = updateHash;
	opacity_slider.oninput = change;
	opacity_slider.onchange = updateHash;
	animate_checkbox.onchange = () => {
		updateHash();
		if (!animate_checkbox.checked) draw();
	};

	getHash();
	updateHash();
	draw();

	const frame = () => {
		if (animate_checkbox.checked) draw();
		requestAnimationFrame(frame);
	}
	requestAnimationFrame(frame);
};
start();
