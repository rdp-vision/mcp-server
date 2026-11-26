#!/bin/sh
# Adds the Rdp.Vision MCP server to Claude Code. Set RDPV_API_KEY first.
claude mcp add --transport http rdp-vision https://rdp.vision/mcp \
  --header "Authorization: Bearer ${RDPV_API_KEY:?set RDPV_API_KEY to your rv_ key}"
