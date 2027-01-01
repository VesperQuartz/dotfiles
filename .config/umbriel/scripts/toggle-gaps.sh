#!/bin/bash
current=$(umbriel config get layout.gap)
if [ "$current" = "0" ]; then
  umbriel config set layout.gap 8
  umbriel config set layout.struts.left 2
  umbriel config set layout.struts.right 2
else
  umbriel config set layout.gap 0
  umbriel config set layout.struts.left 0
  umbriel config set layout.struts.right 0
fi
