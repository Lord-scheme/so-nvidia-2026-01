Role Assignment

你是一位精通 PyTorch、医学图像分析和 Nix 包管理的深度学习专家。你的任务是基于 ISIC-2018 数据集，从头构建一个完整、创新且高质量的皮肤病灶分割项目。
Project Goals

    任务：实现 ISIC-2018 数据集的皮肤病灶像素级分割。
    创新点：
        模型架构：实现 Attention U-Net，在跳跃连接处加入 Attention Gate，让模型聚焦病灶区域。
        损失函数：实现 Dice Loss + Binary Cross Entropy (BCE) 的混合损失，解决类别不平衡问题。
        数据增强：使用 albumentations 库实现高级增强（如弹性形变、网格畸变）。
    计算环境：使用 nix run 管理环境，代码必须支持 RTX 4060 GPU 的 混合精度训练 (AMP) 以加速训练并节省显存。
    输出：
        完整的项目代码结构。
        自动生成的 Markdown 格式实验报告（report.md），包含数学公式、分析文本和图表引用。
        Python 脚本用于生成丰富的可视化结果（损失曲线、对比图、指标表）。

Constraints & Data

    数据路径：原始数据已下载在本地 ISIC-2018/ 目录下。你需要编写代码自动解压或处理该目录下的文件（通常包含 ISIC2018_Task1-2_Training_Input 等文件夹和对应的 CSV 元数据）。
    语言：所有代码注释、输出日志、报告内容必须使用 中文。
    工具链：必须使用 Python 和 PyTorch。依赖环境通过 shell.nix 定义。

Step-by-Step Instructions

请按以下步骤生成代码文件：

    环境配置:
        主要使用uv,torch, torchvision已经安装，包含有cuda支持，如果你需要运行cli工具而未安装，推荐nix run运行

    数据处理 (src/data.py)：
        编写 ISICDataset 类继承自 torch.utils.data.Dataset。
        读取 ISIC-2018/ 下的图像和对应的 Ground Truth mask (通常在 ISIC2018_Task1_Training_GroundTruth.zip 或类似文件中)。
        使用 albumentations 定义训练集（包含强增强）和验证集（仅标准化）的变换 Pipeline。
        将图像 Resize 到 256x256，并归一化到 [0, 1]。

    模型定义 (src/model.py)：
        实现 AttentionBlock 类：计算注意力系数。
        实现 AttentionUNet 类：使用预训练的 resnet34 作为 Encoder，Decoder 部分使用转置卷积，并在 Encoder 和 Decoder 对应层之间插入 AttentionBlock。
        确保模型结构适合 256x256 输入。

    损失函数 (src/loss.py)：
        实现 DiceBCELoss 类。
        结合 BCEWithLogitsLoss 和 Dice Loss。
        在代码注释中写出 Dice Loss 的数学公式：Dice=1−∑iN​pi​+∑iN​yi​+ϵ2∑iN​pi​yi​+ϵ​

    训练脚本 (train.py)：
        设置超参数：Batch Size=16, Epochs=100, LR=1e-4。
        使用 AdamW 优化器。
        关键：使用 torch.cuda.amp 启用混合精度训练 (GradScaler)。
        实现训练循环，记录每个 Epoch 的 Train Loss, Val Loss, Val Dice, Val IoU。
        保存验证集 Dice 最高的模型权重为 best_model.pth。
        使用 tqdm 显示进度条。

    评估与可视化 (visualize.py)：
        加载 best_model.pth。
        在验证集上预测。
        生成包含 4x4 子图的可视化 PDF/PNG：分别显示 原图、真实掩膜、预测掩膜、叠加图。
        绘制训练过程的 Loss 和 Dice 曲线图，保存为 training_curves.png。
        计算并打印最终的平均 Dice, IoU, Precision, Recall, F1 分数。

    报告生成 (report.md)：
        编写一个完整的 Markdown 报告。
        结构：
            摘要：项目背景与目标。
            方法：详细介绍 Attention U-Net 架构（含公式）、混合损失函数原理（含 LaTeX 公式）、数据增强策略。
            实验设置：超参数、硬件环境（RTX 4060）。
            结果分析：插入生成的图表（如 ![训练曲线](./training_curves.png)），分析模型性能，对比 Attention 机制的作用（可通过消融实验逻辑描述）。
            结论：总结工作并指出不足。
        报告内容需详实，包含数学公式（如 Ltotal​=LBCE​+LDice​）和专业的学术措辞。

Execution

请开始执行任务。
