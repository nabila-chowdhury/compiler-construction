int main() {
    int x = 8 - 3 - 2;
    int y = x + 2 * 5;
    if (y >= 10) {
        y = y / 2;
    } else {
        y = 0;
    }
    while (y > 0) {
        y = y - 1;
    }
    return y;
}
