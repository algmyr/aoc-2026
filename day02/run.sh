#!/bin/bash
dyalogscript main.dyalog 2> >(grep -v "^Fontconfig " >&2)
