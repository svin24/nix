{ pkgs, ... }:
let
  modelsDir = "/run/media/john/Secondary/llama.cpp";
in
{
  home.packages = [ pkgs.llama-cpp-vulkan ];

  systemd.user.services.llama-cpp = {
    Unit = {
      Description = "llama.cpp server";
      After = [ "run-media-john-Secondary.mount" ];
      RequiresMountsFor = [ "/run/media/john/Secondary" ];
    };
    Service = {
      Environment = [
        "LLAMA_CACHE=${modelsDir}"
        "HF_HOME=${modelsDir}/huggingface"
        "HUGGINGFACE_HUB_CACHE=${modelsDir}/huggingface/hub"
        "GGML_VK_VISIBLE_DEVICES=0"
      ];
      ExecStart = "${pkgs.llama-cpp-vulkan}/bin/llama serve --models-dir ${modelsDir} -ngl all --host 127.0.0.1 --port 9931";
      Restart = "always";
      RestartSec = 3;
    };
    Install.WantedBy = [ "default.target" ];
  };
}
