import wasm from "../zig-out/bin/worker.wasm";

type WorkerExports = WebAssembly.Exports & {
  memory: WebAssembly.Memory;
  message_ptr(): number;
  message_len(): number;
  generate_message(): void;
};

function add(left: number, right: number): number {
  return left + right;
}

const instance = await WebAssembly.instantiate(wasm, {
  env: { add },
});
const { memory, message_ptr, message_len, generate_message } =
  instance.exports as WorkerExports;

export default {
  fetch(): Response {
    generate_message();
    const message = new Uint8Array(memory.buffer, message_ptr(), message_len());

    return new Response(message, {
      headers: {
        "content-type": "text/plain; charset=utf-8",
      },
    });
  },
} satisfies ExportedHandler<Env>;
