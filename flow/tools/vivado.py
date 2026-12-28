# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2026 David Schröder

from notcl import TclTool

class Vivado(TclTool):
    called_object_pos = "last"
    
    def cmdline(self):
        return ["vivado",
            "-mode", "tcl",
            "-nojournal",
            "-source", self.script_name()
        ]
