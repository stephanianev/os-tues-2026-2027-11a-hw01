#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>

void read_error(char *name) {
    write(2, "./tail: error reading '", 23);
    write(2, name, strlen(name));
    perror("': ");
}

int main(int argc, char *argv[]) {
    char buf[4096], c;

    for (int i = 1; i < argc; i++) {
        int fd = open(argv[i], O_RDONLY);
        if (fd < 0) {
            write(2, "./tail: cannot open '", 21);
            write(2, argv[i], strlen(argv[i]));
            perror("' for reading: ");
            continue;
        }

        if (argc > 2) {
            write(1, "\n==> ", 5);
            write(1, argv[i], strlen(argv[i]));
            write(1, " <==\n", 5);
        }

        // Пробно четене за директория
        if (read(fd, &c, 1) < 0) {
            read_error(argv[i]);
            close(fd);
            continue;
        }

        long size = lseek(fd, 0, SEEK_END);
        if (size < 0) {
            read_error(argv[i]);
            close(fd);
            continue;
        }

        // Търсим назад 10-ия '\n'. Започваме от size-2, защото последният символ (ако е '\n') не започва нов ред.
        long start = 0;                     // ако няма 10 реда, печатаме от началото
        int count = 0;
        int failed = 0;
        for (long pos = size - 2; pos >= 0; pos--) {
            if (lseek(fd, pos, SEEK_SET) < 0 || read(fd, &c, 1) < 0) {
                failed = 1;
                break;
            }

            if (c == '\n' && ++count == 10) {
                start = pos + 1;            // редовете започват след този '\n'
                break;
            }
        }
        
        if (failed || lseek(fd, start, SEEK_SET) < 0) {
            read_error(argv[i]);
            close(fd);
            continue;
        }

        // Копираме от намерената позиция до края
        int r;
        while ((r = read(fd, buf, sizeof(buf))) > 0) {
            if (write(1, buf, r) < 0) {
                perror("./tail: error writing 'standard output'");
                exit(1);
            }
        }
        if (r < 0)
            read_error(argv[i]);

        close(fd);
    }
    return 0;
}