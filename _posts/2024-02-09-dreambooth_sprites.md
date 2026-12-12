---
title: Fine Tuning Game Sprites with Dreambooth
description: I used Dreambooth to fine tune Stable Diffusion to make sprites for Blastro.
---
{% include play-blastro.html %}

I used [Dreambooth](https://dreambooth.github.io/) to fine tune a few different image models to generate sprites for my game, [Blastro](/2023/11/28/blastro.html). My goal was to produce about 100 sprites each for enemy ships, asteroids, and projectiles, to be selected at random when the objects are spawned. This post documents my process, and the code described below can be found [here](https://github.com/mikerjacobi/dreambooth). First the fun stuff, here are some of the final outputs.

![A grid of generated pixel-art enemy ships](/assets/dreambooth_sprites/1.jpg)

![A grid of generated asteroids in many colors and textures](/assets/dreambooth_sprites/2.jpg)

![A grid of generated pixel-art projectiles](/assets/dreambooth_sprites/3.jpg)

To seed the models, I used DALL-E 3 to generate images that matched the vibe of what I was going for. I only needed to create four images of each type to get good enough results from the fine tuned models.

<div class="figure-row">
  <img src="/assets/dreambooth_sprites/4.png" alt="ChatGPT generating a top-down 2D pixelated spaceship with the nose facing up">
  <img src="/assets/dreambooth_sprites/5.jpg" alt="ChatGPT generating a brightly colored asteroid representing a desert biome">
</div>

I used HuggingFace's [train\_dreamboth\_lora.py](https://github.com/huggingface/diffusers/blob/main/examples/dreambooth/test_dreambooth_lora.py) script to do the training. I called this script via **train.sh**, which is really just a config file that specifies things like the location of the training images, an "instance prompt" that allows Stable Diffusion to associate the new images with a specific term, and some hyperparameters that influence training. This script takes about five minutes to run on my GTX 4090. I posted the model weights to HuggingFace - [here's the ship model](https://huggingface.co/mikerjacobi/blastro-ship-model), and I reported the training output to [Weights and Biases](http://wandb.com). It was a quick way to see interim training artifacts as the training process executed. Here's a sample that I pulled from W&B of the ships and asteroids while the training was about half way through.

<div class="figure-row">
  <img src="/assets/dreambooth_sprites/6.png" alt="Weights and Biases sample of a ship partway through training">
  <img src="/assets/dreambooth_sprites/7.png" alt="Weights and Biases sample of asteroids partway through training">
</div>

After training, I wrote a script per model to execute sampling. For my purposes, I needed the images to be uniformly sized and centered, and have the background removed. I used the [rembg](https://github.com/danielgatis/rembg) library for the background removal, and then ensured the left over pixels were scaled and centered. The outputs aren't perfect, and there's a fair amount of quality variation between samples. To address this, I added some heuristics to mark a given processed sample as a keeper or not. For instance, for the ships, I calculated a vertical symmetry score and had a threshold for the number of pixels that were non-fully transparent. If a given ship scored high enough by this definition, it was a keeper. From there, the sample code just sits in a loop generating, processing, scoring, and saving outputs until it gets enough keepers.

At that point, it was just a matter of loading the images into Blastro, and telling the objects to select a sprite, along with some random scaling. And here's everything in-game!

<video src="/assets/dreambooth_sprites/8.mp4" autoplay loop muted playsinline aria-label="Blastro gameplay using the generated ships, asteroids, and projectiles"></video>
