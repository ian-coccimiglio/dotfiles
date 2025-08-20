
# === Application Binaries ===
[[ -d "$HOME/.emacs.d/bin" ]] && export PATH="$HOME/.emacs.d/bin:$PATH" # DOOM emacs
[[ -d "/opt/cuda/bin" ]] && export PATH="/opt/cuda/bin:$PATH" # CUDA toolkit
[[ -d "$HOME/Fiji.app" ]] && export PATH="$HOME/Fiji.app:$PATH" # Fiji ImageJ

# === Library Paths ===
# CUDA libraries
if [[ -d "/opt/cuda/lib64" ]]; then
    export LD_LIBRARY_PATH="/opt/cuda/lib64:${LD_LIBRARY_PATH:-}"
fi

# === Tool Configuration ===
# XLA/JAX CUDA configuration
[[ -d "/opt/cuda" ]] && export XLA_FLAGS="--xla_gpu_cuda_data_dir=/opt/cuda"
