import Link from 'next/link';

export default function Home() {
  return (
    <div className="space-y-8">
      <section className="text-center py-12">
        <h1 className="text-4xl font-bold mb-4">Welcome to Field Report Hub</h1>
        <p className="text-xl text-gray-600 dark:text-gray-400 mb-8">
          Your personal field journal for outdoor adventures
        </p>
        <Link
          href="/reports/new"
          className="inline-block bg-blue-600 hover:bg-blue-700 text-white font-semibold px-6 py-3 rounded-lg transition-colors"
        >
          Create New Report
        </Link>
      </section>

      <section className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        <StatCard title="Total Trips" value="0" subtitle="This Year" />
        <StatCard title="Fish Caught" value="0" subtitle="All Time" />
        <StatCard title="Photos Taken" value="0" subtitle="All Time" />
        <StatCard title="Locations" value="0" subtitle="Visited" />
      </section>

      <section className="mt-12">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-2xl font-bold">Recent Reports</h2>
          <Link
            href="/reports"
            className="text-blue-600 hover:text-blue-700 font-medium"
          >
            View All
          </Link>
        </div>
        <div className="bg-gray-100 dark:bg-gray-800 rounded-lg p-8 text-center">
          <p className="text-gray-600 dark:text-gray-400">
            No reports yet. Start by creating your first field report!
          </p>
        </div>
      </section>
    </div>
  );
}

function StatCard({ title, value, subtitle }: { title: string; value: string; subtitle: string }) {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow-md p-6">
      <h3 className="text-gray-600 dark:text-gray-400 text-sm font-medium mb-2">
        {title}
      </h3>
      <p className="text-3xl font-bold mb-1">{value}</p>
      <p className="text-gray-500 dark:text-gray-500 text-sm">{subtitle}</p>
    </div>
  );
}
