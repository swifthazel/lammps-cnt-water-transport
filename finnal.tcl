# =================================================================
# VMD Script: Convert Packmol PDB to LAMMPS Data (Full Style)
# =================================================================

# 1. 加载 TopoTools 插件
package require topotools

# 2. 加载你的 Packmol 输出文件
# 请确保当前目录下有 system.pdb
mol new system.pdb

# 3. 设置盒子尺寸 (Box Dimensions)
# -----------------------------------------------------------------
# 注意：X=76, Y=24 是你的周期性边界
# Z=200 是为了给两端留出足够的真空层 (你的原子在 -35 到 35 之间)
# -----------------------------------------------------------------
#pbc set {76.0 24.0 200.0} -all
# 2. 【核心修复】立即设置盒子尺寸！
# X=76.0, Y=24.0, Z=200.0 (真空模型)
# alpha=90, beta=90, gamma=90 (正交盒子)
molinfo top set {a b c} {76.0 24.0 200.0}
molinfo top set {alpha beta gamma} {90.0 90.0 90.0}

puts "Box dimensions set to: [molinfo top get {a b c}]"
# 4. 自动猜测并重连化学键 (主要针对水分子)
# Packmol 生成的 PDB 没有键信息，这一步至关重要
mol bondsrecalc top
topo guessangles

# 5. 定义原子选择集
# 这里使用了常见的命名规则，Packmol 通常会保留源 PDB 的原子名
set sel_cnt  [atomselect top "resname CNT or name C"]
set sel_watO [atomselect top "name OH2 O OW"]
set sel_watH [atomselect top "name H1 H2 HW HW1 HW2"]
set sel_na   [atomselect top "resname NA or name NA"]
set sel_cl   [atomselect top "resname CL or name CL"]

# 6. 分配原子类型 (Atom Types)
# 对应 LAMMPS in 文件中的顺序：1=C, 2=O, 3=H, 4=Na, 5=Cl
$sel_cnt  set type 1
$sel_watO set type 2
$sel_watH set type 3
$sel_na   set type 4
$sel_cl   set type 5

# 7. 分配原子质量 (Masses)
$sel_cnt  set mass 12.011
$sel_watO set mass 15.9994
$sel_watH set mass 1.008
$sel_na   set mass 22.990
$sel_cl   set mass 35.453

# 8. 分配原子电荷 (Charges) - 基于经典力场 (如 CHARMM27/TIP3P)
# -----------------------------------------------------------------
# CNT (纯碳管通常显电中性)
$sel_cnt  set charge 0.000

# TIP3P 水模型标准电荷
$sel_watO set charge -0.834
$sel_watH set charge 0.417

# 离子电荷
$sel_na   set charge 1.000
$sel_cl   set charge -1.000
# -----------------------------------------------------------------

# 9. 重新根据距离判定键类型 (清理可能存在的错误长键)
topo retypebonds

# 10. 检查系统总电荷
set all [atomselect top all]
set total_charge [eval vecadd [$all get charge]]
puts "--------------------------------------------------"
puts "System Check:"
puts [format "Total Charge: %.4f (Should be close to 0.0)" $total_charge]
puts "Number of Atoms: [$all num]"
puts "--------------------------------------------------"

# 11. 导出 LAMMPS Data 文件
# 使用 'full' 样式 (包含电荷和分子拓扑)
topo writelammpsdata system.data full

puts "SUCCESS! system.data has been generated."
puts "You can now use this file in your LAMMPS input script."
