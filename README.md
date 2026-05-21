# Cadence Concept HDL Script Tools

[![GitHub](https://img.shields.io/badge/GitHub-hudlxyz%2Fconcept--hdl--tools-blue?logo=github)](https://github.com/hudlxyz/concept-hdl-tools)

A collection of automation scripts for **Cadence Allegro Design Entry HDL (Concept HDL) 16.6** schematic capture.

## Repository

- **GitHub**: [https://github.com/hudlxyz/concept-hdl-tools](https://github.com/hudlxyz/concept-hdl-tools)
- **Clone**: `git clone https://github.com/hudlxyz/concept-hdl-tools.git`

## Tools

### 1. rename_page_nets.tcl — Batch rename net signal names on current page

**Description**: Rename specified net signal names from old to new on the current schematic page.  
**Note**: Only modifies wire labels on the current page, NOT the global signal definitions.

#### Usage (Recommended: script command)

In the Concept HDL schematic window command line, type:
```
script F:/concept-hdl-tools/rename_nets.scr
```

This will execute the pre-configured signal renames (see `rename_nets.scr` to edit mappings).

#### Advanced: Tcl Shell usage

If you have access to the Tcl Shell (Tools -> Tcl/Tk Tools), you can use the Tcl script directly:
```tcl
cd F:/concept-hdl-tools
source rename_page_nets.tcl
rename_page_nets {{DATA_IN DATA_INPUT} {CLK_OLD CLK_NEW}}
```

#### Via mapping file

Create a `mapping.txt` with signal pairs:
```
# comment line
DATA_IN   DATA_INPUT
CLK_OLD   CLK_NEW
RST_N     RESET_N
```

Then run:
```
script F:/concept-hdl-tools/run_from_file.scr
```

#### Interactive input

In Tcl Shell:
```tcl
source rename_page_nets.tcl
rename_page_nets_interactive
```

## License

MIT