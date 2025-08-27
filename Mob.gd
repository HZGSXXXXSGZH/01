extends RigidBody2D # 继承RigidBody2D节点所有属性和功能

func _ready(): # _ready()回调函数。当节点加载完成，并加入场景树时，会自动执行这里的代码。
	var mob_types = Array($AnimatedSprite2D.sprite_frames.get_animation_names()) #$AnimatedSprite2D：获取子节点，.sprite_frames：获取AnimatedSprite2D节点SpriteFrames资源，包含所有可用动画，.get_animation_names()：返回包含所有动画名称的数组，Array()：返回数组显式地转换一个 Array 类型，确保类型正确，var mob_types = ：将包含动画名称的数组赋值给mob_types变量
	$AnimatedSprite2D.animation = mob_types.pick_random() # .pick_random()是 Array 的一个方法，随机返回数组里的一个元素。从所有动画名字里随机挑一个。然后赋值给 AnimatedSprite2D.animation，表示要切换成这个动画。
	$AnimatedSprite2D.play() # 让 AnimatedSprite2D 播放当前设置的动画（上一步随机的那个）。
	
func _on_visible_on_screen_notifier_2d_screen_exited(): # 节点离开屏幕可见区，立即将该节点从内存中移除。visible_on_screen_notifier_2d 是一个 VisibleOnScreenNotifier2D 节点。这个节点的作用是监视其父节点是否在屏幕的可见区域内。
	queue_free() # 安全删除节点。queue 为“排队”。不会立即删除节点，将节点的删除操作放入一个队列中，在当前帧处理完所有逻辑后，再进行删除。避免节点被使用时（例如在 _process() 函数中）立即删除它所导致的潜在错误。

func _on_VisibilityNotifier2D_screen_exited(): # 信号回调函数。监测到节点完全离开了游戏视口,触发 screen_exited 信号，调用函数。_on_ 信号回调函数,VisibilityNotifier2D 信号节点类型。screen_exited 信号名称。
	queue_free() # 安全销毁节点函数。调用 queue_free() 节点,添加待销毁队列中。
