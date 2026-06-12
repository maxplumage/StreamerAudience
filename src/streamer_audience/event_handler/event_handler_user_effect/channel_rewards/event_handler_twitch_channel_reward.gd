extends EventHandlerUserEffect
class_name EventHandlerTwitchChannelReward

var title: String = ""
var input: String = ""
var rejection_reason: String = ""
var _redemption_data: Dictionary = {}



func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		title = data_get("data:reward:title", "unknown")
		input = data_get("data:user_input", "")
		_redemption_data.userId = user_id
		_redemption_data.userName = user_name
		_redemption_data.reward = data_get("data:reward:title")
		_redemption_data.rewardId = data_get("data:reward:id")
		_redemption_data.redemptionId = data_get("data:id")
		_redemption_data.rawInput = input
		handle_viewer(get_message_user_id(), get_message_user_name())
	
	if what == NOTIFICATION_PRE_EVENT_CHECKS:
		if user_name == input:
			mark_as_failed("you cannot target yourself with a channel reward.")
	
	if what == NOTIFICATION_HANDLE_EVENT:
		get_viewer(user_name).is_sleeping = false
	
	if what == NOTIFICATION_EVENT_SUCCESS:
		streamer_bot.do_action("c7c448a5-48cd-4848-9045-5ea485267542", _redemption_data)
		print(get_message_user_name(), "[", get_message_user_name(), 
				"] has redeemed ", title, " with input ", input)
	
	if what == NOTIFICATION_EVENT_FAILED:
		streamer_bot.refund_reward(_redemption_data, get_failed_reason())
	
	mark_call_as_finished(what)
