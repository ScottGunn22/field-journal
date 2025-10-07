export default function ReportsPage() {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <h1 className="text-3xl font-bold">Timeline</h1>
        <div className="flex gap-4">
          <input
            type="text"
            placeholder="Search reports..."
            className="px-4 py-2 border rounded-lg dark:bg-gray-800 dark:border-gray-700"
          />
          <select className="px-4 py-2 border rounded-lg dark:bg-gray-800 dark:border-gray-700">
            <option value="">All Activities</option>
            <option value="fishing">Fishing</option>
            <option value="photography">Photography</option>
            <option value="hiking">Hiking</option>
            <option value="camping">Camping</option>
          </select>
        </div>
      </div>

      <div className="bg-gray-100 dark:bg-gray-800 rounded-lg p-12 text-center">
        <p className="text-gray-600 dark:text-gray-400 text-lg">
          No reports found. Create your first field report to get started!
        </p>
      </div>
    </div>
  );
}
