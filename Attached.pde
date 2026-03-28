import ddf.minim.*;
import ddf.minim.analysis.*;
import ddf.minim.effects.*;
import ddf.minim.signals.*;
import ddf.minim.spi.*;
import ddf.minim.ugens.*;

import algorithms.noise.*;

OpenSimplexNoiseKS generator;
float theta;
float sf = 0.003f;
float tf = 0.43f;
int loopFrames = 118;

AudioPlayer track;
FFT fft;
Minim minim;

int nRows = 67;
float diameter;
float diameterPerc = 0.96;
float initialX;
float distance;

color[][] colors;
color newClr;

int cnt = 1;

public void setup() {
    size(1080, 1080, P2D);
    frameRate(60);
    smooth(4);
    fill(255);
    noStroke();
    blendMode(ADD);
    colorMode(HSB, 360);

    generator = new OpenSimplexNoiseKS(420);

    minim = new Minim(this);
    track = minim.loadFile("attached.wav", 1024);
    track.loop();

    //fft = new FFT(track.bufferSize(), track.sampleRate());
    
    //fft.logAverages(70, 2);
    diameter = float(width) / nRows;
    distance = diameter;
    diameter *= diameterPerc;

    initialX = float(width) / nRows / 2.0;

    colors = new color[nRows][nRows];
    for (int i = 0; i < nRows; i++) {
        for (int j = 0; j < nRows; j++) {
            colors[i][j] = color(360);
        }
    }
}

public void drawCircle(float x, float y, float diameter, color clr) {
    fill(clr);
    circle(x, y, diameter);
}

public void draw() {
    //fft.forward(track.mix);
    int current_frame = (frameCount - 1) % loopFrames;
    theta = map(current_frame, 0, loopFrames, 0, TWO_PI);

    background(0);

    int i = 0;
    int frame = (frameCount - 1) % loopFrames;
    if (frame == 0) {
        newClr = color(random(360), random(360), 360);
        cnt += 1;
    }
    for (float x = initialX; x < width; x += distance) {
        int j = 0;
        for (float y = initialX; y < width; y += distance) {
            float rand = (float)(generator.eval(x * sf, y * sf, tf * 0.1 * frameCount));
            
            if (frame >= 0 && frame < 20) {
                float rand2 = (float)(generator.eval(x * sf, y * sf, 5 * cnt + tf * cos(theta), tf * sin(theta)));
                if (rand2 > map(frame, 0, 19, 0.7, -0.9)) {
                    colors[i][j] = newClr;
                }
            }
            if (rand > 0) {
                if (rand < 0.01) rand = 0.01;
                float dia2 = map(log(rand) / log(10) / 2 + 1, 0, 1, 0, diameter);
                drawCircle(x, y, dia2, colors[i][j]);
            }
            //drawCircle(x, y, diameter, colors[i][j]);
            j += 1;
        }
        i += 1;
    }
}
