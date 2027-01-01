{ ... }:
{
  users.users.john = {
    isNormalUser = true;
    description = "Hey there!";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
      "input"
      "libvirtd"
      "adbusers"
      "docker"
      "tty"
    ];
    subUidRanges = [
      {
        startUid = 100000;
        count = 65536;
      }
    ];
    subGidRanges = [
      {
        startGid = 100000;
        count = 65536;
      }
    ];
  };

  security.sudo.extraRules = [
    {
      users = [ "john" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
