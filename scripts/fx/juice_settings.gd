class_name PRJuiceSettings
extends RefCounted
## Cài đặt juice dùng chung (accessibility). Ngài chốt: tối ưu diện tích,
## icon tả, không lạm dụng text — nhưng hiệu ứng phải tắt/giảm được.
var reduce_shake := false
var reduce_flash := false
var shake_scale := 1.0
var flash_scale := 1.0
func effective_shake() -> float:
	return 0.0 if reduce_shake else shake_scale
func effective_flash() -> float:
	return 0.15 if reduce_flash else flash_scale
