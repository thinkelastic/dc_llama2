# Llama-2 Transformer Inference for Sega Dreamcast

A Dreamcast port of [llama2.c](https://github.com/karpathy/llama2.c) - a pure C implementation of Llama-2 transformer model inference, designed to run on the Sega Dreamcast console using KallistiOS (KOS).

## Credits

This project is a fork/port of [karpathy/llama2.c](https://github.com/karpathy/llama2.c) by Andrej Karpathy. The original project provides a minimal, readable implementation of Llama-2 inference in pure C. This Dreamcast port adapts it to run on the Sega Dreamcast console.

**Original Project**: [https://github.com/karpathy/llama2.c](https://github.com/karpathy/llama2.c)

## Overview

This project brings large language model inference to the Sega Dreamcast. The implementation includes:

- Full Llama-2 transformer architecture (attention, feed-forward networks, RMSNorm)
- Byte Pair Encoding (BPE) tokenizer
- Multiple sampling strategies (greedy, temperature-based, top-p/nucleus sampling)
- Both text generation and chat modes
- ROMdisk-based model loading

## Changes from Original

This Dreamcast port includes the following modifications:

- **Removed `sys/mman.h` support**: Replaced memory-mapped file I/O with `malloc()` for compatibility with KallistiOS
- **ROMdisk model loading**: Models are loaded from a ROMdisk instead of regular filesystem
- **Dreamcast console output**: Implemented text output using KallistiOS's `conio` library for Dreamcast console display
- **Pre-configured model**: Includes the [TinyStories 260K model](https://huggingface.co/karpathy/tinyllamas/blob/main/stories260K/readme.md) from Hugging Face

## Features

- **Pure C Implementation**: No external dependencies beyond standard C libraries and KallistiOS
- **Full Transformer Architecture**: Implements attention mechanisms, feed-forward networks, and RoPE positional encoding
- **Flexible Sampling**: Supports greedy decoding, temperature sampling, and top-p (nucleus) sampling
- **Chat Mode**: Implements Llama-2 chat format with system prompts
- **ROMdisk Integration**: Models are embedded in ROMdisk for easy distribution

## Requirements

- **KallistiOS (KOS)**: Dreamcast development environment
  - Install KOS and set up your development environment
  - Ensure `KOS_BASE` environment variable is set
- **Dreamcast Toolchain**: GCC toolchain for SH-4 architecture
- **Model Files**: 
  - `model.bin`: Llama-2 model checkpoint (must be in the format expected by this implementation)
  - `tokenizer.bin`: Tokenizer binary file
  - The included model is the [TinyStories 260K model](https://huggingface.co/karpathy/tinyllamas/blob/main/stories260K/readme.md) from Hugging Face

## Project Structure

```
dc_llama2/
├── run.c              # Main implementation (transformer, tokenizer, sampler)
├── Makefile           # Build configuration for KOS
└── romdisk/          # ROMdisk directory (embedded in binary)
    ├── model.bin     # Model weights
    └── tokenizer.bin # Tokenizer data
```

## Building

1. Ensure KallistiOS is properly installed and configured
2. Place your model files in the `romdisk/` directory:
   - `model.bin`: Your Llama-2 model checkpoint
   - `tokenizer.bin`: Your tokenizer file
3. Build the ROMdisk image (this happens automatically during build):
   ```bash
   make romdisk.img
   ```
4. Compile the project:
   ```bash
   make
   ```
5. The output will be `run.elf`, which can be run on Dreamcast hardware or emulators

## Running on Dreamcast

To load and run the compiled binary on your Dreamcast:

```bash
dc-tool-ip -t <ip_address> -x run.elf
```

Replace `<ip_address>` with your Dreamcast's IP address. Make sure your Dreamcast is running a compatible bootloader (like DreamShell) that supports network loading.

## Usage

### Command Line Options

```
run <checkpoint> [options]

Options:
  -t <float>  Temperature in [0,inf], default 1.0
  -p <float>  Top-p (nucleus) sampling value in [0,1], default 0.9
  -s <int>    Random seed, default time(NULL)
  -n <int>    Number of steps to run for, default 1024. 0 = max_seq_len
  -i <string> Input prompt
  -z <string> Optional path to custom tokenizer (default: /romdisk/tokenizer.bin)
  -m <string> Mode: generate|chat, default: generate
  -y <string> Optional system prompt in chat mode
```

### Examples

**Text Generation:**
```bash
run /romdisk/model.bin -n 256 -i "Once upon a time"
```

**Chat Mode:**
```bash
run /romdisk/model.bin -m chat -i "Hello!" -y "You are a helpful assistant."
```

**Custom Temperature and Top-p:**
```bash
run /romdisk/model.bin -t 0.8 -p 0.95 -n 512 -i "The future of AI"
```

## Implementation Details

### Architecture Components

- **Transformer**: Full multi-head attention with RoPE positional encoding
- **Tokenizer**: BPE tokenizer with UTF-8 support and byte fallback
- **Sampler**: Supports greedy, multinomial, and top-p sampling strategies
- **Memory Management**: Efficient memory mapping of model weights

### Performance Considerations

- Uses OpenMP for parallel matrix multiplication (if available)
- KV cache for efficient autoregressive generation
- Model weights are loaded via `malloc()` instead of memory mapping (Dreamcast-specific change)

### Limitations

- Model size is limited by available Dreamcast RAM
- Performance depends on model size and complexity
- First iteration may be slower due to initialization overhead

## Technical Notes

- The implementation uses ROMdisk to embed model files directly in the binary
- Console output uses Dreamcast's `conio` library for text rendering via KallistiOS
- Model loading uses `malloc()` instead of `mmap()` for compatibility with KallistiOS
- Model checkpoint format: Config header followed by weight data (same as original llama2.c)

## License

This project maintains the same MIT license as the original [llama2.c](https://github.com/karpathy/llama2.c) project. Please refer to the original project's LICENSE file and the Llama-2 model license for model usage terms.

## Acknowledgments

- **Original Implementation**: [karpathy/llama2.c](https://github.com/karpathy/llama2.c) by Andrej Karpathy
- **Model**: [TinyStories 260K](https://huggingface.co/karpathy/tinyllamas/blob/main/stories260K/readme.md) from Hugging Face
- **KallistiOS**: Dreamcast development environment

