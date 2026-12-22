[
  (block)
  (match_expr)
  (all_expr)
  (race_expr)
  (construct_expr)
  (list_expr)
  (parameters)
  (call_expr)
  (generic_call_expr)
  (block_string)
  (manifest_item)
] @fold

; Fold from the keyword so leading attributes stay visible.
(struct_item "struct" @fold "}" @fold)
(enum_item "enum" @fold "}" @fold)
(service_item "service" @fold "}" @fold)
(layer_item "layer" @fold "}" @fold)
(trait_item "trait" @fold "}" @fold)
(impl_item "impl" @fold "}" @fold)
