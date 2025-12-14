target = run.elf
OBJS = run.o romdisk.o

all: rm-elf $(target)

include $(KOS_BASE)/Makefile.rules

KOS_CFLAGS += -Os -fdata-sections -ffunction-sections

clean:
	rm -f $(target) $(OBJS) romdisk.*

rm-elf:
	-rm -f $(target)

$(target): $(OBJS)
	kos-cc -o $(target) $(KOS_START) $(OBJS) -lkosutils $(KOS_LIBS) -lconio $(KOS_LIBS)

run.o: run.c
	kos-cc $(KOS_CFLAGS) -c run.c -o run.o

romdisk.img:
	$(KOS_GENROMFS) -f romdisk.img -d romdisk -v

romdisk.o: romdisk.img
	/opt/toolchains/dc/kos/utils/bin2o/bin2o romdisk.img romdisk romdisk.o

cdi: $(target)
	mkdcdisc -e $(target) -o $(target:.elf=.cdi)
