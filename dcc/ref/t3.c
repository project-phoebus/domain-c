typedef enum { red, green, blue } color;
double scale[3] = { 1.0, 2.5, -3.0 };
char *names[] = { "red", "green", "blue" };

int pick(c, x)
color c;
double x;
{
    switch (c) {
    case red:
        return (int) (x * scale[0]);
    case green:
        x = x / scale[1];
        break;
    default:
        x = -x;
    }
    while (x > 10.0)
        x -= scale[2];
    printf("%s %f\n", names[(int) c], x);
    return x >= 0.0 || c == blue;
}
