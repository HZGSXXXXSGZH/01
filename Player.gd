extends Area2D # 检测碰撞

signal hit # signal 是信号机制

@export var speed = 400 # 玩家移动速度(像素/秒)
var screen_size # 变量 窗口大小

func _ready():# 节点进入场景树（Scene Tree）时，被调用一次
	screen_size = get_viewport_rect().size # 屏幕上可见的区域
	hide() # 隐藏节点

func _process(delta): # 每帧调用
	var velocity = Vector2.ZERO # 初始速度

	if Input.is_action_pressed("keyboard_UP"): # 键盘输入 上
		velocity.y -= 1
	if Input.is_action_pressed("keyboard_Down"): # 键盘输入 下
		velocity.y += 1
	if Input.is_action_pressed("keyboard_Left"): # 键盘输入 左
		velocity.x -= 1
	if Input.is_action_pressed("keyboard_Right"): # 键盘输入 右
		velocity.x += 1

	if velocity.length() > 0: # 角色移动是否为0
		velocity = velocity.normalized() * speed # 所有方向相同速度移动
		$AnimatedSprite2D.play() # 播放动画(角色01)
	else:
		$AnimatedSprite2D.stop() # 停止动画(角色01)

	position += velocity * delta # 更新节点的位置
	position = position.clamp(Vector2.ZERO, screen_size) # (默认位置Vector2.ZERO，(100,100)),限制在指定的范围内
	
	if velocity.x != 0: # 水平速度是否不为0
		$AnimatedSprite2D.animation = &"Role_Protagonist01" # 角色水平移动,AnimatedSprite2D 节点动画切换到名为 "walk" 的动画
		$AnimatedSprite2D.flip_v = false # 垂直翻转精灵，false 确保左右不会上下颠倒
		$AnimatedSprite2D.flip_h = velocity.x < 0 # velocity.x < 0 水平速度是否小于 0，向左移动,左移为 true，flip_h 也为 true，水平翻转精灵，朝左边。向右移，velocity.x 大于 0，为 false，flip_h 也为 false，（默认通常是右边）
	elif velocity.y != 0: # 不在水平移动,if不满足，查垂直速度是否不为 0，是否上下移动
		$AnimatedSprite2D.animation = &"Role_Protagonist01" # 垂直移动，动画切换到名为 "up" 的动画
		#$AnimatedSprite2D.flip_v = velocity.y > 0 # velocity.y > 0 垂直速度是否大于 0，向下移动,向下为 true，flip_v 也为 true，精灵垂直翻转，朝向下。向上移，velocity.y 小于 0，为 false，flip_v 也为 false，（默认通常是向上）
		rotation = PI if velocity.y > 0 else 0 # 垂直移动设置旋转角度，大于0向下移动，rotation为 PI（180 度， velocity.y 不大于 0（= 0 或< 0），止或上移动,rotation为0度
		
func start(pos): # 定义一个名为 start 的函数，它接收一个位置参数 pos。
	position = pos # 将当前节点的位置设置为传入的 pos。
	rotation = 0 # 节点旋转角度为0
	show() # 显示当前节点（使其可见）
	$CollisionShape2D.disabled = false # 启用CollisionShape2D的碰撞形状，使其可以正常工作。.disabled，为true，碰撞形状（collision shape）禁用状态，无法检测碰撞。=false将disabled为false，启用碰撞形状

func _on_Player_body_entered(_body):# 信号连接结果,被触发时调用这个函数。_on_Player_body_entered 函数名，_on_信号回调函数，Player发出信号的节点名，body_entered信号名。_body函数参数，进入碰撞区域的物体（body）。_表示参数在函数体内没有被使用
	hide() # 调用函数隐藏节点。
	hit.emit() # 发射自定义信号，名为hit。emit()函数用于信号，连接信号的节点知道事件发生了。
	$CollisionShape2D.set_deferred(&"disabled", true) # 延迟禁用节点的子节点**CollisionShape2D**。set_deferred() 函数,推迟到下一帧空闲时执行。&"disabled" 设置属性是disabled。true将disabled设为true，禁用碰撞形状。
