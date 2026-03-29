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
int totalFrames = 4141;

AudioPlayer track;
FFT fft;
Minim minim;

int nRows = 67;
float diameter;
float diameterPerc = 0.96;
float initialX;
float distance;
float minThresh = -0.2;

color[][] colors;
float[][] intensity;
color newClr;

int warmingFrames = 20;
int coolingFrames = 20;
int cnt = 1;

float[] maxAmp;
float maxxAmp = 300;

int[][] coords = {{5, 23}, {5, 29}, {6, 23}, {6, 24}, {6, 25}, {6, 26}, {6, 27}, {6, 28}, {6, 29}, {7, 23}, {7, 29}, {9, 23}, {9, 24}, {11, 23}, {11, 24}, {11, 25}, {11, 26}, {11, 27}, {11, 28}, {11, 29}, {12, 24}, {13, 25}, {14, 24}, {15, 23}, {15, 24}, {15, 25}, {15, 26}, {15, 27}, {15, 28}, {15, 29}, {17, 34}, {18, 34}, {19, 34}, {19, 35}, {19, 36}, {19, 37}, {19, 38}, {19, 39}, {19, 40}, {20, 34}, {21, 24}, {21, 25}, {21, 26}, {21, 27}, {21, 28}, {21, 29}, {21, 34}, {22, 23}, {22, 26}, {23, 23}, {23, 26}, {23, 35}, {23, 36}, {23, 37}, {23, 38}, {23, 39}, {24, 24}, {24, 25}, {24, 26}, {24, 27}, {24, 28}, {24, 29}, {24, 34}, {24, 40}, {25, 34}, {25, 40}, {26, 23}, {26, 34}, {26, 40}, {27, 23}, {27, 35}, {27, 36}, {27, 37}, {27, 38}, {27, 39}, {28, 23}, {28, 24}, {28, 25}, {28, 26}, {28, 27}, {28, 28}, {28, 29}, {29, 23}, {30, 23}, {32, 23}, {33, 23}, {33, 34}, {33, 35}, {34, 23}, {34, 24}, {34, 25}, {34, 26}, {34, 27}, {34, 28}, {34, 29}, {34, 36}, {35, 23}, {35, 37}, {35, 38}, {35, 39}, {35, 40}, {36, 23}, {36, 36}, {37, 34}, {37, 35}, {39, 24}, {39, 25}, {39, 26}, {39, 27}, {39, 28}, {39, 29}, {39, 35}, {39, 36}, {39, 37}, {39, 38}, {39, 39}, {40, 23}, {40, 26}, {40, 34}, {40, 40}, {41, 23}, {41, 26}, {41, 34}, {41, 40}, {42, 24}, {42, 25}, {42, 26}, {42, 27}, {42, 28}, {42, 29}, {42, 34}, {42, 40}, {43, 35}, {43, 36}, {43, 37}, {43, 38}, {43, 39}, {44, 24}, {44, 25}, {44, 26}, {44, 27}, {44, 28}, {45, 23}, {45, 29}, {45, 34}, {45, 35}, {45, 36}, {45, 37}, {45, 38}, {45, 39}, {46, 23}, {46, 29}, {46, 40}, {47, 23}, {47, 29}, {47, 40}, {48, 40}, {49, 34}, {49, 35}, {49, 36}, {49, 37}, {49, 38}, {49, 39}, {50, 23}, {50, 24}, {50, 25}, {50, 26}, {50, 27}, {50, 28}, {50, 29}, {51, 26}, {52, 26}, {53, 23}, {53, 24}, {53, 25}, {53, 26}, {53, 27}, {53, 28}, {53, 29}, {55, 23}, {55, 24}, {55, 25}, {55, 26}, {55, 27}, {55, 28}, {55, 29}, {55, 58}, {55, 59}, {55, 60}, {55, 61}, {55, 62}, {56, 23}, {56, 26}, {56, 29}, {56, 58}, {56, 60}, {56, 62}, {57, 23}, {57, 26}, {57, 29}, {57, 58}, {57, 62}, {58, 23}, {58, 29}, {59, 58}, {59, 59}, {59, 60}, {59, 61}, {59, 62}, {60, 23}, {60, 24}, {60, 25}, {60, 26}, {60, 27}, {60, 28}, {60, 29}, {60, 58}, {60, 62}, {61, 23}, {61, 29}, {61, 59}, {61, 60}, {61, 61}, {62, 23}, {62, 29}, {63, 24}, {63, 25}, {63, 26}, {63, 27}, {63, 28}, {63, 62}};
boolean[][] text;

float[][] bars;
int loop = 0;

class Wave{
    int startFrame;
    int endFrame;
    color clr;
    OpenSimplexNoiseKS gen;
    boolean textWave = false;
    float speedFactor = 1.0;

    int warmFrames = warmingFrames;
    int coolFrames = coolingFrames;

    public Wave(int start, int end, color clr, int seed) {
        this.startFrame = start;
        this.endFrame = end;
        this.clr = clr;
        this.gen = new OpenSimplexNoiseKS(seed);
    }

    public Wave(int start, int end, color clr, int seed, int warmFrames, int coolFrames) {
        this.startFrame = start;
        this.endFrame = end;
        this.clr = clr;
        this.gen = new OpenSimplexNoiseKS(seed);
        this.warmFrames = warmFrames;
        this.coolFrames = coolFrames;
    }

    public Wave(int start, int end, color clr, int seed, boolean text) {
        this.startFrame = start;
        this.endFrame = end;
        this.clr = clr;
        this.gen = new OpenSimplexNoiseKS(seed);
        this.textWave = true;
    }

    public Wave(int start, int end, color clr, int seed, float speedFactor) {
        this.startFrame = start;
        this.endFrame = end;
        this.clr = clr;
        this.gen = new OpenSimplexNoiseKS(seed);
        this.speedFactor = speedFactor;
    }

    public void draw() {
        int frame = (frameCount - 1) % totalFrames;
        if (frame >= this.startFrame && frame <= this.endFrame) {
            int i = 0;
            for (float x = initialX; x < width; x += distance) {
                int j = 0;
                for (float y = initialX; y < width; y += distance) {
                    if (textWave && text[i][j]) {
                        j += 1;
                        continue;
                    }
                    float thresh = minThresh;
                    if (frame <= startFrame + warmFrames / speedFactor) {
                        thresh = map(frame, startFrame, startFrame + warmFrames / speedFactor, 1.0, minThresh);
                    }
                    if (frame >= endFrame - coolFrames / speedFactor) {
                        thresh = map(frame, endFrame - coolFrames / speedFactor, endFrame, minThresh, 1.0);
                    }

                    float rand = (float)(gen.eval(x * sf, y * sf, tf * 0.1 * speedFactor * (frameCount % totalFrames)));
                    if (rand > thresh) {
                        float rand2 = map(rand, thresh, 1.0, 0.01, 1.0);
                        float dia2 = map(log(rand2) / log(10) / 2 + 1, 0, 1, 0, diameter);
                        //drawCircle(x, y, dia2, colors[i][j]);
                        colors[i][j] = clr;
                        intensity[i][j] = dia2;
                    }
                    j += 1;
                }
                i += 1;
            }
        }
    }
}

class Wave2{
    int startFrame;
    int endFrame;
    color clr;
    boolean textWave = false;
    float speedFactor = 1.0;
    float waveWidth;

    public Wave2(int start, int end, color clr, float width) {
        this.startFrame = start;
        this.endFrame = end;
        this.clr = clr;
        this.waveWidth = width;
    }

    public void draw() {
        int frame = (frameCount - 1) % totalFrames;
        float current_dist = map(frame, startFrame, endFrame, 0.0, width * 2.0);
        if (frame >= this.startFrame && frame <= this.endFrame) {
            int i = 0;
            for (float x = initialX; x < width; x += distance) {
                int j = 0;
                for (float y = initialX; y < width; y += distance) {
                    float dist = dist(width / 2.0, height / 2.0, x, y);
                    float diff = abs(dist - current_dist);
                    float dia2 = 0.0;
                    if (diff <= waveWidth) {
                        dia2 = map(diff, 0.0, waveWidth, diameter, 0);
                    }
                    //drawCircle(x, y, dia2, colors[i][j]);
                    colors[i][j] = clr;
                    intensity[i][j] = dia2;
                    j += 1;
                }
                i += 1;
            }
        }
    }
}

class Wave3{
    int startFrame;
    int endFrame;
    color clr;
    boolean textWave = false;
    float speedFactor = 1.0;
    float waveWidth;
    float widthDiff;

    public Wave3(int start, int end, color clr, float width) {
        this.startFrame = start;
        this.endFrame = end;
        this.clr = clr;
        this.waveWidth = width;
        this.widthDiff = width / 2;
    }

    public void draw() {
        int frame = (frameCount - 1) % totalFrames;
        float current_dist = map(frame, startFrame, endFrame, 0.0, width * 2.0);
        float thetaOffset = map(frame, startFrame, endFrame, 0.0, TWO_PI);
        if (frame >= this.startFrame && frame <= this.endFrame) {
            int i = 0;
            for (float x = initialX; x < width; x += distance) {
                int j = 0;
                for (float y = initialX; y < width; y += distance) {
                    float dist = dist(width / 2.0, height / 2.0, x, y);
                    float theta = atan2(y - height / 2.0, x - width / 2.0) + thetaOffset;
                    if (theta > PI) theta -= TWO_PI;
                    if (theta > 0) theta = -theta;
                    int bar = int(map(theta, -PI, PI, 0.0, fft.avgSize() * 0.85 - 0.001));
                    float dia2 = 0.0;
                    float avg;
                    if (loop == 0) {
                        avg = fft.getAvg(bar);
                        bars[frameCount - 1][bar] = avg;
                    } else {
                        avg = bars[(frameCount - 1) % totalFrames][bar];
                    }
                    float widthOffset = map(log(max(1, avg)), 0.0, log(maxxAmp), 0, waveWidth);
                    if (dist <= widthOffset) {
                        dia2 = map(dist, 0, widthOffset, diameter, 0);
                        colors[i][j] = clr;
                        intensity[i][j] = dia2;
                    }
                    //drawCircle(x, y, dia2, colors[i][j]);
                    j += 1;
                }
                i += 1;
            }
        }
    }
}

class Wave5{
    int startFrame;
    int endFrame;
    color clr;
    float waveWidth;
    float x, y;

    public Wave5(int start, int end, color clr, float x, float y, float width) {
        this.startFrame = start;
        this.endFrame = end;
        this.clr = clr;
        this.waveWidth = width;
        this.x = x;
        this.y = y;
    }

    public void draw() {
        int frame = (frameCount - 1) % totalFrames;
        float intensityFactor = 1.0;
        float param = frame - (this.startFrame + this.endFrame) / 2.0;
        param = map(param, (this.startFrame - this.endFrame) / 2.0, (this.endFrame - this.startFrame) / 2.0, -1.0, 1.0);
        intensityFactor = 1 - param * param;
        if (frame >= this.startFrame && frame <= this.endFrame) {
            int i = 0;
            for (float x = initialX; x < width; x += distance) {
                int j = 0;
                for (float y = initialX; y < width; y += distance) {
                    float dist = dist(this.x, this.y, x, y);
                    float dia2 = 0.0;
                    float wdth = waveWidth * intensityFactor;
                    if (dist <= wdth) {
                        dia2 = map(dist, 0, wdth, diameter, 0);
                        colors[i][j] = clr;
                        intensity[i][j] = dia2;// * intensityFactor;
                    }
                    //drawCircle(x, y, dia2, colors[i][j]);
                    j += 1;
                }
                i += 1;
            }
        }
    }
}

ArrayList<Wave> waves;
ArrayList<Wave2> waves2;
Wave3 wave3;
ArrayList<Wave> waves4;
ArrayList<Wave5> waves5;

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
    track.play();

    fft = new FFT(track.bufferSize(), track.sampleRate());
    
    fft.logAverages(70, 4);

    bars = new float[totalFrames][fft.avgSize()];

    diameter = float(width) / nRows;
    distance = diameter;
    diameter *= diameterPerc;

    initialX = float(width) / nRows / 2.0;

    intensity = new float[nRows][nRows];
    colors = new color[nRows][nRows];
    for (int i = 0; i < nRows; i++) {
        for (int j = 0; j < nRows; j++) {
            colors[i][j] = color(360);
        }
    }

    text = new boolean[nRows][nRows];
    for (int i = 0; i < coords.length; i++){
        text[coords[i][0]][coords[i][1]] = true;
    }

    maxAmp = new float[fft.avgSize()];

    waves = new ArrayList<>();
    waves2 = new ArrayList<>();
    waves4 = new ArrayList<>();
    waves5 = new ArrayList<>();
    waves.add(new Wave(0, loopFrames - 1, color(300, 360, 360), 420));
    waves.add(new Wave(loopFrames - 40, loopFrames * 2 - 1, color(360, 360, 360), 520));
    waves.add(new Wave(loopFrames  * 2 - 40, loopFrames * 3 - 1, color(60, 360, 360), 620));
    waves.add(new Wave(loopFrames  * 3 - 40, loopFrames * 4 - 1, color(120, 360, 360), 720, true));
    waves.add(new Wave(loopFrames  * 4 - 40, loopFrames * 5 - 1, color(180, 360, 360), 820, true));
    waves.add(new Wave(loopFrames  * 5 - 40, loopFrames * 6 - 1, color(240, 360, 360), 920));
    waves.add(new Wave(loopFrames  * 6 - 40, loopFrames * 7 - 1, color(300, 360, 360), 1020));
    waves.add(new Wave(loopFrames  * 7 - 40, loopFrames * 8 - 1, color(360, 360, 360), 1120));

    
    waves.add(new Wave(loopFrames  * 8 - 20, loopFrames * 12 - 20, color(30, 360, 360), 1120, 0.5));
    waves.add(new Wave(loopFrames  * 10 - 50, loopFrames * 12 - 20, color(90, 360, 360), 1120, 0.5));
    waves.add(new Wave(loopFrames  * 10 + 10, loopFrames * 12 - 20, color(150, 360, 360), 1120, 0.5));
    waves.add(new Wave(loopFrames  * 10 + 70, loopFrames * 12 - 20, color(210, 360, 360), 1120, 0.5));
    waves.add(new Wave(loopFrames  * 10 + 130, loopFrames * 12 - 20, color(270, 360, 360), 1120, 0.5));

    waves.add(new Wave(loopFrames * 12 - 60, loopFrames * 16 - 20, color(30, 360, 360), 1220, 0.5));
    waves.add(new Wave(loopFrames  * 13 - 50, loopFrames * 16 - 20, color(60, 360, 360), 1220, 0.5));
    //waves.add(new Wave(loopFrames  * 13 - 30, loopFrames * 16 - 20, color(90, 360, 360), 1220, 0.5));
    waves.add(new Wave(loopFrames  * 13 - 10, loopFrames * 16 - 20, color(150, 360, 360), 1220, 0.5));
    waves.add(new Wave(loopFrames  * 14 - 70, loopFrames * 16 - 20, color(180, 360, 360), 1220, 0.5));
    waves.add(new Wave(loopFrames  * 14 - 10, loopFrames * 16 - 20, color(210, 360, 360), 1220, 0.5));
    waves.add(new Wave(loopFrames  * 14 + 50, loopFrames * 16 - 20, color(240, 360, 360), 1220, 0.5));
    waves.add(new Wave(loopFrames  * 14 + 110, loopFrames * 16 - 20, color(270, 360, 360), 1220, 0.5));

    for(int i = 0; i < 16; i++)
        waves2.add(new Wave2(loopFrames * 16 - 40 + 29 * i, loopFrames * 16 + 29 * i, color((300 + i * 30) % 360, 360, 360), width / 1.8));
    for(int i = 16; i < 32; i++) {
        int start = int(map(i, 16, 32, loopFrames * 16 + 29 * 16 - 50, loopFrames * 16 + 29 * 30));
        waves4.add(new Wave(start, min(start + 120, loopFrames * 16 + 29 * 30), color((300 + i * 30) % 360, 360, 360), 1320 + 100 * i, 17, 10));
    }
    
    wave3 = new Wave3(loopFrames * 16 + 29 * 30, loopFrames * 16 + 29 * 62, color(300, 360, 360), width * 0.65);

    waves5.add(new Wave5(loopFrames * 16 + 29 * 62, loopFrames * 16 + 29 * 62 + 10, color(330, 360, 360), width / 4.0, height / 4.0, width / 5.0));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 30, loopFrames * 16 + 29 * 62 + 40, color(360, 360, 360), width * 0.7, height * 0.4, width / 4.8));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 60, loopFrames * 16 + 29 * 62 + 70, color(30, 360, 360), width * 0.2, height * 0.6, width / 4.6));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 90, loopFrames * 16 + 29 * 62 + 100, color(60, 360, 360), width * 0.4, height * 0.7, width / 4.4));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 120, loopFrames * 16 + 29 * 62 + 130, color(90, 360, 360), width * 0.8, height * 0.3, width / 4.2));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 150, loopFrames * 16 + 29 * 62 + 160, color(120, 360, 360), width * 0.5, height * 0.6, width / 4.0));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 180, loopFrames * 16 + 29 * 62 + 190, color(150, 360, 360), width * 0.6, height * 0.2, width / 3.8));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 210, loopFrames * 16 + 29 * 62 + 220, color(180, 360, 360), width * 0.3, height * 0.8, width / 3.6));
    
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 240, loopFrames * 16 + 29 * 62 + 250, color(210, 360, 360), width * 0.3, height * 0.6, width / 3.4));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 270, loopFrames * 16 + 29 * 62 + 280, color(240, 360, 360), width * 0.7, height * 0.2, width / 3.2));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 300, loopFrames * 16 + 29 * 62 + 310, color(270, 360, 360), width * 0.4, height * 0.7, width / 3.0));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 330, loopFrames * 16 + 29 * 62 + 340, color(300, 360, 360), width * 0.8, height * 0.6, width / 2.8));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 360, loopFrames * 16 + 29 * 62 + 370, color(210, 360, 360), width * 0.5, height * 0.3, width / 2.6));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 390, loopFrames * 16 + 29 * 62 + 400, color(240, 360, 360), width * 0.2, height * 0.8, width / 2.4));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 420, loopFrames * 16 + 29 * 62 + 430, color(270, 360, 360), width * 0.7, height * 0.3, width / 2.2));
    waves5.add(new Wave5(loopFrames * 16 + 29 * 62 + 450, loopFrames * 16 + 29 * 62 + 456, color(300, 360, 360), width * 0.5, height * 0.5, width / 2.0));
}

public void drawCircle(float x, float y, float diameter, color clr) {
    fill(clr);
    circle(x, y, diameter);
}

public void draw() {
    fft.forward(track.mix);
    int current_frame = (frameCount - 1) % loopFrames;
    theta = map(current_frame, 0, loopFrames, 0, TWO_PI);

    if (frameCount == totalFrames + 1) {
        loop += 1;
        for (int i = 0; i < nRows; i++) {
            for (int j = 0; j < nRows; j++) {
                intensity[i][j] = 0;
            }
        }
    }
    if (frameCount == totalFrames * 2 + 1) {
        noLoop();
    }

    background(0);

    for (Wave wave : waves) {
        wave.draw();
    }

    for (Wave2 wave : waves2) {
        wave.draw();
    }

    for (Wave wave : waves4) {
        wave.draw();
    }

    wave3.draw();

    if ((frameCount - 1) % totalFrames > 40) {
        for (Wave5 wave : waves5) {
            wave.draw();
        }
    }

    int i = 0;
    for (float x = initialX; x < width; x += distance) {
        int j = 0;
        for (float y = initialX; y < width; y += distance) {
            if (intensity[i][j] > 0.1) {
                drawCircle(x, y, intensity[i][j], colors[i][j]);
            }
            intensity[i][j] *= 0.3;
            j += 1;
        }
        i += 1;
    }

    if (loop == 1) {
        saveFrame("output/frame-####.png");
    }
}
