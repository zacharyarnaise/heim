{
  hostSpec = {
    name = "calcifer";
    kind = "desktop";
    isWork = true;
    isDeployer = true;

    kbdModel = "pc105";
    kbdLayout = "us";
    kbdOptions = ["compose:caps" "shift:both_capslock_cancel"];

    cpuThermalZone = 1;
    hasDiscreteGPU = true;
    hasSwap = true;
  };
}
