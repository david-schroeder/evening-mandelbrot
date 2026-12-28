# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2024 RVLab Contributors
# Modified by David Schröder 2026

"""The flow library: the program and testbench registries and the tool
wrappers (flow/tools/), without a flow framework.

The flow itself is the pycrossflow project in crossflow/ (`xflow ls`), which
turns these registries into its parameter space. Edit them to add a program
or a testbench.
"""

# Testbenches
# -----------

# Module testbenches: src/tb/<name>.sv, wave file src/design/wave/<name>.do
# (system_tb is always there)
module_tbs = [
]
