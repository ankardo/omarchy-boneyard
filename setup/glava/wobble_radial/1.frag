in vec4 gl_FragCoord;

#request uniform "screen" screen
uniform ivec2 screen;

#request uniform "audio_sz" audio_sz
uniform int audio_sz;

#include ":util/smooth.glsl"
#include "@radial.glsl"
#include ":wobble_radial.glsl"

#request uniform "audio_l" audio_l
#request transform audio_l "window"
#request transform audio_l "fft"
#request transform audio_l "gravity"
#request transform audio_l "avg"
uniform sampler1D audio_l;

#request uniform "audio_r" audio_r
#request transform audio_r "window"
#request transform audio_r "fft"
#request transform audio_r "gravity"
#request transform audio_r "avg"
uniform sampler1D audio_r;

out vec4 fragment;

#define TWOPI 6.28318530718
#define PI 3.14159265359
#define WOBBLE_AMOUNT 30.0

#define RADIUS_PROPORTION 0.27
#define AMPLIFY_FACTOR 0.15

#define NBARS 360
#define BAR_WIDTH 2.5

void main() {
    fragment = vec4(0, 0, 0, 0);

    float new_center_x = screen.x * 0.5;
    float new_center_y = screen.y * 1.25 / 2.0;

    float dx = gl_FragCoord.x - new_center_x;
    float dy = gl_FragCoord.y - new_center_y;

    float d = sqrt((dx * dx) + (dy * dy));
    float theta = atan(dy, dx);

    float min_screen_dim = min(float(screen.x), float(screen.y));
    float C_RADIUS_dynamic = min_screen_dim * RADIUS_PROPORTION;
    float AMPLIFY_dynamic = min_screen_dim * AMPLIFY_FACTOR;

    float idx = theta + ROTATE;
    float dir = mod(abs(idx), TWOPI);
    if (dir > PI) idx = -sign(idx) * (TWOPI - dir);
    if (INVERT > 0) idx = -idx;

    float pos = int(abs(idx) / (TWOPI / NBARS)) / float(NBARS / 2);
    #define smooth_f(tex) smooth_audio(tex, audio_sz, pos)
    float audio_val;
    if (idx > 0) audio_val = smooth_f(audio_l);
    else          audio_val = smooth_f(audio_r);
    #undef smooth_f

    float dynamic_base = C_RADIUS_dynamic + (audio_val * WOBBLE_AMOUNT);
    float bar_height = audio_val * AMPLIFY_dynamic;

    if (d > dynamic_base) {
        const float section = (TWOPI / NBARS);
        const float center = (section / 2.0F);
        float m = mod(theta, section);
        float ym = d * sin(center - m);

        if (abs(ym) < BAR_WIDTH / 2) {

            if (d <= (dynamic_base + bar_height)) {

                float progress = (d - dynamic_base) / bar_height;

                vec4 c_base = vec4(0.05, 0.05, 0.05, 0.95);
                vec4 c_mid  = vec4(0.4, 0.4, 0.4, 1.0);
                vec4 c_tip  = vec4(1.0, 1.0, 1.0, 1.0);

                vec4 final_color;

                if (progress < 0.4) {
                    final_color = mix(c_base, c_mid, progress / 0.4);
                } else {
                    final_color = mix(c_mid, c_tip, (progress - 0.4) / 0.6);
                }

                float horizontal_fade = 1.0 - smoothstep(0.0, BAR_WIDTH / 2, abs(ym));
                final_color.a *= horizontal_fade;

                fragment = final_color;
            }
        }
    }
}
