LINUX_DIR := linux

.PHONY: all linux run clean

all: linux

linux:
	./$(LINUX_DIR)/build.sh

run:
	./$(LINUX_DIR)/run.sh

clean:
	rm -rf ./$(LINUX_DIR)/build
