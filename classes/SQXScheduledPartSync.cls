global class SQXScheduledPartSync implements Schedulable {
	global void execute(SchedulableContext sc) {
        SQXPartProductSyncService.syncPartsToProducts();
    }

    public static void scheduleJob() {
        String cron = '0 0 6 * * ?'; // 6 AM GMT daily
        System.schedule('Daily Part-Product Sync', cron, new SQXScheduledPartSync());
    }
}