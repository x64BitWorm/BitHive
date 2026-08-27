#include <stdint.h>

// 1. Объявляем тип callback-функции на стороне C
typedef void (*DartCallback)(const char*);

// 2. Вспомогательная функция для вызова (bridge)
static void invoke_callback(DartCallback cb, char* val) {
    cb(val);
}
