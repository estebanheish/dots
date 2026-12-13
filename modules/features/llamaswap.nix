{config, ...}: {
  flake.nixosModules.llamaswap = {
    pkgs,
    lib,
    ...
  }: let
    port = 11344;

    # Repair LoRA for the AtomicChat v6 GGUFs (their README: ~19% fewer output tokens)
    repairLora = pkgs.fetchurl {
      url = "https://huggingface.co/AtomicChat/Qwen4-35B-A3B-Uncensored-GGUF/resolve/main/Qwen4-35B-A3B-Uncensored-Repair-LoRA.gguf";
      hash = "sha256-O33NRD44L4OKLjmoog1Jm+4q3y8QldHpniY5dWGPsa4=";
    };

    llama-cpp =
      (pkgs.llama-cpp.override {
        rocmSupport = true;
        blasSupport = true;
        rocmGpuTargets = ["gfx1100"];
      }).overrideAttrs (
        oldAttrs: {
          cmakeFlags =
            (oldAttrs.cmakeFlags or [])
            ++ [
              "-DGGML_NATIVE=ON"
              "-DGGML_HIP=ON"
              "-DGPU_TARGETS=gfx1100"
              "-DCMAKE_BUILD_TYPE=Release"
            ];

          preConfigure = ''
            export NIX_ENFORCE_NO_NATIVE=0
            ${oldAttrs.preConfigure or ""}
          '';
        }
      );

    llama-server = lib.getExe' llama-cpp "llama-server";

    env = [
      "XDG_CACHE_HOME=/var/cache/llama-swap"
      "HIP_VISIBLE_DEVICES=0"
    ];

    models = {
      "qwen4-35b" = {
        inherit env;
        cmd = builtins.concatStringsSep " " [
          "${llama-server}"
          "--port \${PORT}"
          "-hf unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_XL"
          "--no-mmproj"
          # no -ot here: --fit aborts if tensor overrides are set
          "--load-mode mmap"
          "--lazy-mode on"
          "--fit on"
          "--fit-target 1536"
          "-c 131072"
          "-np 1"
          "-fa on"
          "--cache-type-k q8_0"
          "--cache-type-v q8_0"
          "-b 4096"
          "-ub 1024"
          "-t 16"
          "--spec-type draft-mtp"
          "--spec-draft-n-max 2"
          "--temp 1.0"
          "--top-p 0.95"
          "--top-k 20"
          "--min-p 0.0"
          "--presence-penalty 0.0"
          "--repeat-penalty 1.0"
          "--jinja"
        ];
      };

      "qwen4-35b-uncensored" = {
        inherit env;
        cmd = builtins.concatStringsSep " " [
          "${llama-server}"
          "--port \${PORT}"
          # AD-IQ4_XS (~35.4 GB) is the closest size/quality match to the UD-Q4_K_XL above (~36.2 GB)
          # repo quants are named AD-*; shard 2 is the PLE n-gram table, -hf pulls both shards
          "-hf AtomicChat/Qwen4-35B-A3B-Uncensored-GGUF:AD-IQ4_XS"
          "--lora ${repairLora}"
          "--no-mmproj"
          # no -ot here: --fit aborts if tensor overrides are set
          "--load-mode mmap"
          "--lazy-mode on"
          "--fit on"
          "--fit-target 1536"
          "-c 131072"
          "-np 1"
          "-fa on"
          "--cache-type-k q8_0"
          "--cache-type-v q8_0"
          "-b 4096"
          "-ub 1024"
          "-t 16"
          # NOTE: draft-mtp needs MTP tensors in the GGUF; if this model fails to
          # load, drop the two --spec-* lines (AtomicChat doesn't advertise MTP support)
          "--spec-type draft-mtp"
          "--spec-draft-n-max 2"
          "--temp 1.0"
          "--top-p 0.95"
          "--top-k 20"
          "--min-p 0.0"
          "--presence-penalty 0.0"
          "--repeat-penalty 1.0"
          "--jinja"
        ];
      };
    };
  in {
    services.llama-swap = {
      enable = true;
      inherit port;
      openFirewall = true;
      listenAddress = "0.0.0.0";

      settings = {
        healthCheckTimeout = 1000;
        inherit models;
      };
    };

    systemd.services.llama-swap.serviceConfig.CacheDirectory = "llama-swap";

    environment.sessionVariables.LLAMA_SWAP_KEY = "none";

    home-manager.users.${config.username} = {
      home.packages = [pkgs.deepseek-harness];

      # applies to every dsh profile; the per-profile patches stay writable for the dsh UI
      home.file.".dsh/cordis.patch.yml" = {
        source = ../../configs/dsh/cordis.patch.yml;
        force = true;
      };

      xdg.desktopEntries.llama-swap = {
        name = "llama-swap WebUI";
        exec = "xdg-open http://localhost:11344";
        terminal = false;
      };
    };
  };
}
