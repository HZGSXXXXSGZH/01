extends Node # 继承 Node 类

@export var mob_scene: PackedScene # @export 把这个变量暴露到编辑器 Inspector 面板中显示这个变量，可以直接在编辑器里给它赋值，不需要代码中硬编码。打包好的场景，PackedScene用来实例化出新的节点
var score # var: 声明变量。score变量名。

func game_over(): # game_over() 游戏结束时被调用，停止两个计时器。是 function 的缩写。
	$ScoreTimer.stop() # 计时器
	$MobTimer.stop() # 计时器
	$HUD.show_game_over() # $获取节点。HUD 代表 Head-Up Display 游戏界面。.show_game_over() 是在 HUD 节点调用 show_game_over。显示游戏结束界面
	$Music.stop() # $Music 游戏背景音乐的节点。.stop() 停止播放。
	$DeathSound.play() # $DeathSound 死亡音效节点。.play() 播放角色死亡特定音效

func new_game(): # new_game() 被调用时，初始化游戏状态
	score = 0 # 积分重置为 0
	get_tree().call_group(&"mobs", &"queue_free") # get_tree() 获取场景树（scene tree）。.call_group("mobs", "queue_free") 场景树调用 call_group 找到所有被分组为 "mobs" 的节点。queue_free" 调用所有属于 "mobs" 组的节点，将自己从场景中移除并释放内存。
	$Player.start($StartPosition.position) # 告诉 Player 节点，调用 start()，并将位置设置到 StartPosition 节点位置。通常用于游戏世界起点。
	$StartTimer.start() # 启动名为 StartTimer 的计时器
	$HUD.update_score(score) # 将游戏界面上的分数显示重置或更新。$HUD 是游戏界面节点。.update_score(score) 调用 update_score，并传入 score 变量。
	$HUD.show_message("Get Ready") # 调用 HUD 节点 show_message 屏幕上显示消息"Get Ready"。
	$Music.play() # $Music 音乐节点。.play() 调用音乐节点播放。
	
	
func _on_score_timer_timeout(): # 每当 ScoreTimer 计时器 超时（timeout） ，调用这个函数。
	score += 1 # 变量值加 1
	$HUD.update_score(score)

func _on_start_timer_timeout(): # StartTimer 计时器超时（timeout），执行其中的代码。
	$MobTimer.start() # 计时器
	$ScoreTimer.start() # 计时器
	
	
	
func _on_mob_timer_timeout(): # MobTimer 计时器 超时（timeout），执行其中的代码。
	var mob = mob_scene.instantiate() # 动态生成对象的核心方法。从一个预设好的场景文件（通常称为 mob_scene）中，创建一个新的实例（instance）。，比如一个障碍物。创建后，它会被赋值给变量 mob
	
	# 随机化一个节点（MobSpawnLocation）在一条路径（MobPath）上的位置
	#var mob_spawn_location = $MobPath/MobSpawnLocation # $MobPath/MobSpawnLocation 节点路径.找到 MobPath 节点下 MobSpawnLocation 子节点，mob_spawn_location=，将 MobSpawnLocation 节点赋值给一个名为 mob_spawn_location 的变量。
	var mob_spawn_location = get_node(^"MobPath/MobSpawnLocation") # var 声明变量。mob_spawn_location自定义变量。”。变量存储特定节点的引用。=将右边的值赋给左边的变量。get_node()个函数从场景树中获取一个节点。^"MobPath/MobSpawnLocation"是 get_node() 函数参数，字符串，指定要获取的节点的路径。^节点路径。
	mob_spawn_location.progress = randi() # 沿着预设的路径移动或定位。.progress 节点 浮点数（float），节点路径位置。progress = 0 节点在路径起点。progress 的值随着节点路径移动而增加。progress 最大值通常等于路径的长度（以像素或单位为准）。randi() 内置函数，生成随机整数。函数返回介于 0 和 2^32 - 1，非负随机数。
	
	mob_spawn_location.progress_ratio = randf() # progress_ratio这个属性值范围 0.0 到 1.0，指定节点沿着其父路径上的位置。randf() 内置函数，返回一个随机浮点数，0.0 到 1.0。

	mob.position = mob_spawn_location.position # 将新生成的敌人（mob）的位置设置为随机生成的出生点（mob_spawn_location）的位置。

	var direction = mob_spawn_location.rotation + PI / 2 # mob_spawn_location.rotation: 是 MobSpawnLocation 节点在路径（Path2D）上当前的旋转角度。一个 PathFollow2D 节点会自动根据它在路径上的位置来调整自身的旋转，使其始终面向路径前进的方向。PI / 2: π除以 2，等于 90 度。

	# 给敌人的移动方向添加随机性
	direction += randf_range(-PI / 4, PI / 4) # randf_range()内置函数，返回一个随机浮点数，范围 -PI / 4 和 PI / 4 之间。-PI / 4 约-45度，PI / 4 约45 度。
	mob.rotation = direction # 将最终带有随机偏移量的 direction 角度值，赋给敌人的 rotation 属性。

	# 设置敌人的移动速度和方向
	var velocity = Vector2(randf_range(150.0, 250.0), 0.0) # Vector2() 一个二维向量，表示速度。randf_range(150.0, 250.0) 一个 150 到 250 随机浮点数。(..., 0.0) 速度向量的 x 分量是随机数，y 分量 0，初始速度向量是水平向右。
	mob.linear_velocity = velocity.rotated(direction) # velocity.rotated(direction)将之前创建的、水平向右的速度向量，旋转到前面计算出的 direction（包含随机偏移量的方向）。mob.linear_velocity = ... 将这个旋转后的向量赋值给敌人的 linear_velocity 属性。linear_velocity 是一个节点的核心属性，直接决定节点的移动方向和速度。
	
	add_child(mob) # 将新生成的敌人（mob）添加到当前的场景树中
	
#func _ready(): # 当一个节点及其所有子节点都进入场景树并准备好时，引擎就会自动调用这个函数，且只调用一次。它通常用于节点的初始化设置。
	#new_game() # 自定义的函数，用于开始新一局游戏。
