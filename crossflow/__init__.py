# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2024 RVLab Contributors
# Modified by David Schröder 2026

"""The project's flow on pycrossflow: the parameter space and the artifact kinds.

The rules and actions live in the area modules beside this file (sw, rtl, fpga);
pycrossflow imports them all. The registries (programs, testbenches) and the tool
wrappers stay in the framework-free package `flow/` (flow/__init__.py, flow/tools/).
Usage: docs/source/flow.rst.

    xflow ls                                # parameters, kinds, rules, actions
    xflow get elf sw=minimal                # one program
    xflow get bitstream                     # synthesis, place and route, bitstream
    xflow do program                        # load the bitstream into the board
    xflow do sim_gui sim.tb=system_tb       # a testbench in the Questa GUI
"""

import os
import shutil
from pathlib import Path

from pycrossflow import Artifact, Axis, Flow, Group, Params, tool_version

import flow as reg  # the registries: sw_dirs, sw_arch, module_tbs

CPUS = os.cpu_count() or 8

flow = Flow(resources={
    "cpu": CPUS,
    "questa": int(os.environ.get("QUESTA_JOBS") or 4),  # parallel Questa jobs
    "vivado": 1,
})

# ---------------------------------------------------------------------------
# Parameter space
# ---------------------------------------------------------------------------


@flow.config
class Board(Group):
    """The FPGA board: part, constraints (XDC, in this order), the reference pinout the
    bitstream's pins are checked against, and the device to program over JTAG. Paths are
    relative to the project root."""
    part: str
    xdc: list[str]
    pincheck: str
    hw_device: str


class NexysVideo(Board, default=True):
    """Digilent Nexys Video (Artix-7 200T)."""
    part = "xc7a200tsbg484-1"
    xdc = ["src/design/xdc/ddr.xdc", "src/design/xdc/fpga_top.xdc"]
    pincheck = "src/design/pincheck/pincheck.csv"
    hw_device = "xc7a200t_0"


@flow.config
class NetlistPoint(Params, name="netlist"):
    top: str = "fpga_top"


@flow.config
class Simlib(Params, name="simlib"):
    """Xilinx simulation libraries compiled for Questa: unisims (functional), simprims
    (timing-annotated netlists), secureip (encrypted models)."""
    name: str = Axis("unisims", ["unisims", "simprims", "secureip"])


@flow.config
class Sim(Params, name="sim"):
    """Testbench simulations (tb_batch, sim_gui): the testbench, and for system_tb the
    stage (RTL, post-synthesis functional, post-PNR timing)."""
    tb: str = Axis("system_tb", ["system_tb"] + list(reg.module_tbs))
    stage: str = Axis("rtl", ["rtl", "synfunc", "pnrtime"])


@flow.config
class Tools(Params, name="tools"):
    """Tool versions as derived values: an upgrade changes exactly the artifacts that
    read them."""

    @property
    def questa(self) -> str:
        return tool_version("vsim", "-version")

    @property
    def vivado(self) -> str:
        """The Vivado installation ($XILINX_VIVADO)."""
        return os.environ.get("XILINX_VIVADO", "missing")


def vivado_dir(vivado: str) -> Path:
    """The Vivado installation read as `tools.vivado`, or a clear error."""
    if vivado == "missing":
        raise RuntimeError("XILINX_VIVADO is not set (source setup_flow)")
    return Path(vivado)


# ---------------------------------------------------------------------------
# Artifact kinds
# ---------------------------------------------------------------------------


class Sources(Artifact):
    """RTL and testbench file lists, include directories, defines and IP (.xci)."""
    design_srcs: list[Path]
    tb_srcs: list[Path]
    include_dirs: list[Path]
    defines: dict[str, str]
    xcis: list[Path]


class SimLib(Artifact):
    """A Xilinx simulation library compiled for Questa."""
    lib: Path


class TbBatch(Artifact):
    """A testbench run headless in Questa."""
    dir: Path


class Netlist(Artifact):
    """Vivado synthesis."""
    dcp: Path
    verilog_funcsim: Path
    reports: dict[str, Path]


class Implementation(Artifact):
    """Vivado place and route."""
    dcp: Path
    verilog_timesim: Path
    verilog_funcsim: Path
    sdf: Path
    reports: dict[str, Path]


class Bitstream(Artifact):
    """Bitstream, debug probes and the pin check report."""
    bit_file: Path
    ltx_file: Path
    io_rpt: Path
