{den, ...}: {
  den.aspects.smol-bat = {
    includes = [
      # TODO: is this needed? I think it's an include-all, but there's no aspects?
      den.aspects.smol-bat._
      den.aspects.physical-node
      den.aspects.labNode
      den.aspects.k8s.workerNode
    ];
  };
}
