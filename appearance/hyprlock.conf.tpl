general {
  hide_cursor = true
}
background {
  monitor =
  {{ wallpaper }}
  color = rgb({{ bg_hex }})
  blur_passes = 4
  blur_size = 8
}
input-field {
  monitor =
  size = 381, 67
  position = 0, 0
  halign = center
  valign = center
  rounding = 0
  outline_thickness = 2
  dots_center = true
  font_family = JetBrainsMono Nerd Font
  font_color = rgb({{ fg_hex }})
  outer_color = rgb({{ lock_border }})
  inner_color = rgba({{ bg_hex }}cc)
  check_color = rgb({{ lock_border }})
  fail_color = rgb({{ lock_error }})
  placeholder_text = <span foreground="{{ placeholder }}">Enter password</span>
}
