extends CanvasLayer

signal start_game # 节点发生事件，发出（emit）信号，感兴趣的节点可以“连接”（connect），信号发出时执行特定的函数。

func show_message(text): # func 定义函数。show_message 函数名称，(text) 函数参数，调用函数时，必须传入 text 的值。
	$Message.text = text # $Message 获取节点树中 Message 的子节点。.text = text 传入函数的 text 参数赋值给 $Message 节点的 text 属性，设置了显示内容。
	$Message.show() # 调用 CanvasItem 类（Label 的父类）的 show() 方法，让隐藏的 Message 节点可见。
	$MessageTimer.start() # $MessageTimer 获取节点树中 MessageTimer 的子节点。
	
func show_game_over(): # show_game_over 的函数，游戏失败被调用。
	show_message("Game Over") # 调用 show_message 函数。找到 Message 的子节点,将文本设置为 "Game Over"。显示 Message 节点。启动 MessageTimer 计时器。
	await $MessageTimer.timeout # await 处理异步操作。$MessageTimer.timeout 等待 $MessageTimer 节点发出 timeout 信号。当 await 遇到信号，暂停函数执行，一旦 MessageTimer 计时结束并发出 timeout 信号，await 就完成，show_game_over 函数从暂停的地方继续执行。

	$Message.text = "Dodge the Creeps!" # $ 将 Message 节点的文本内容设置为字符串 "Dodge the Creeps!"，
	$MessageLabel.text = "Dodge the\nCreeps"  # 
	$Message.show() # 调用 Message 节点的 show()，变得可见。
	await get_tree().create_timer(1.0).timeout # await，暂停当前函数的执行，直到指定的信号被发出。get_tree(): 获取场景树的引用。create_timer(1.0):动态创建一个一次性的 Timer 节点，并设置其计时时间 1.0 秒。.timeout是 Timer 节点发出的信号。
	$StartButton.show() # 调用 StartButton 节点 show()，使其可见。代码只在 await 行完成 1秒计时才会执行。
	
func update_score(score): # func 定义函数。update_score 函数名，(score) 函数参数。需要向函数传入 score 变量。
	$ScoreLabel.text = str(score) # 找到场景树中 ScoreLabel 的子节点。在界面显示文本。.text是 Label 节点属性，设置显示文本内容。str(score):转换步骤。str() 函数将数字 score 转换字符串。
	
func _on_start_button_pressed(): # func 定义函数。_on_start_button_pressed 函数名。编辑器中将节点的信号连接到脚本时，start_button 按钮被按下时自动执行。
	$StartButton.hide() # $StartButton 场景树中 StartButton 子节点引用。.hide() 是 CanvasItem 类方法，隐藏节点。点击 按钮 后，立即将 按钮 隐藏。
	start_game.emit() # start_game 自定义信号名称。.emit() 发出信号方法，向所有连接到 start_game 信号节点发出通知。

func _on_message_timer_timeout(): # func 定义函数。_on_message_timer_timeout 函数名。函数响应 message_timer 的 Timer 节点发出的 timeout 信号。计时器时间用完后，函数被自动调用。
	$Message.hide() # Message 子节点引用，上显示信息。.hide(): 是 CanvasItem 类的方法，隐藏节点，屏幕上不可见。

	#$HUD.update_score(score) # 。.update_score(score): 函数调用。(score) 传递函数参数。score 是一个变量。
	$HUD.show_message("Get Ready") # $HUD获取节点引用。.show_message("Get Ready") 函数调用。("Get Ready") 传递给 show_message() 函数参数，一个字符串。

	$HUD.show_game_over() # $HUD 获取节点引用。.show_game_over(): 函数调用，处理“游戏结束”时的所有 UI 逻辑。

	#$HUD.update_score(score)

	get_tree().call_group("mobs", "queue_free") # get_tree() 函数获取场景树（SceneTree）引用。.call_group(...) 是 SceneTree 类方法，向节点组中的所有节点批量执行同一个函数。"mobs": 是第一个参数，一个字符串。指定操作节点组的名称。所有被添加到 "mobs" 组的节点。"queue_free": 第二个参数，字符串。指定了调用函数名。queue_free() 添加到销毁队列中安全地销毁节点。
