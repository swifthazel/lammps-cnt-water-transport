# lampps_纯水—碳纳米管—盐水体系观察盐水浓度变化

为观察浓度差驱动的水分子输运，用 Packmol 和 VMD 搭建含 2,817 个原子的纯水—碳纳米管—盐水体系。

大致流程：
建模：一侧盐水一侧纯水,最外层真空,中间是一排碳纳米管,在NVT系综下

创建build1.inp脚本

运行 packmol < build1.inp

生成了system.pdb文件

在VMD里面找到Tkconcole 运行.tcl文件生成lammps的输入数据

(或者运行脚本命令：vmd -dispdev text -e fix.tcl


最后运行lmp -in  run.in 

生成文件结果有
final1.data
final2.data
log.lammps —输出日志
trajectory.lammpstrj —可vmd查看流动过程模拟


主要文件介绍：
build1.inp :建模文件
na.pdb、cl.pdb、cnt.pdb、tip3p.pdb：第一个是钠离子，第二个是氯离子，第三个是纳米管，第四个是水分子
finnal.data ：结果文件


