extends EventHandlerUserEffect
class_name EventHandlerTwitchChannelReward

var title: String = ""
var redemption_data: Dictionary = {}



func _notification(what: int) -> void:
	if what == NOTIFICATION_SETUP:
		title = data_get("data:reward:title", "unknown")
		redemption_data.userId = user_id
		redemption_data.userName = user_name
		redemption_data.reward = data_get("data:reward:title")
		redemption_data.rewardId = data_get("data:reward:id")
		redemption_data.redemptionId = data_get("data:id")
		redemption_data.rawInput = input
	
	if what == NOTIFICATION_HANDLE_EVENT:
		handle_viewer(get_message_user_id(), get_message_user_name())
		get_viewer(user_name).is_sleeping = false
		event_set_status(true)
	
	if what == NOTIFICATION_EVENT_FINISHED:
		if is_success():
			streamer_bot.do_action("c7c448a5-48cd-4848-9045-5ea485267542", redemption_data)
			print(get_message_user_name(), "[", get_message_user_name(), 
					"] has redeemed ", title, " with input ", input)
